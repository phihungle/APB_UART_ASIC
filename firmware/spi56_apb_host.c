/*
 * Pico C11 SDK host driver implementation for tt_um_hust_apb_uart.
 */
#include "spi56_apb_host.h"

static bool pio_spi_byte_nb(PIO pio, uint sm, uint8_t tx_byte, uint8_t *rx_out, uint64_t deadline_us) {
    while (pio_sm_is_tx_fifo_full(pio, sm)) {
        if (time_us_64() >= deadline_us) {
            return false;
        }
    }
    pio_sm_put(pio, sm, ((uint32_t)tx_byte) << 24);

    while (pio_sm_is_rx_fifo_empty(pio, sm)) {
        if (time_us_64() >= deadline_us) {
            return false;
        }
    }
    *rx_out = (uint8_t)(pio_sm_get(pio, sm) & 0xFFu);
    return true;
}

/* Initialize software CS_n GPIO and 3-instruction PIO SPI Mode 0 state machine */
uint8_t tt_spi56_sm_init(tt_spi56_t *dev, PIO pio, uint sm, uint offset,
                         uint pin_cs_n, uint pin_sclk, uint pin_mosi, uint pin_miso,
                         uint32_t sclk_hz) {
    if (dev == NULL || sclk_hz == 0u || sclk_hz > TT_SPI56_MAX_SCLK_HZ ||
        pin_cs_n >= 32u || pin_sclk >= 32u || pin_mosi >= 32u || pin_miso >= 32u) {
        return SPI56_STATUS_EINVAL;
    }

    dev->pio             = pio;
    dev->sm              = sm;
    dev->pin_cs_n        = pin_cs_n;
    dev->xfer_timeout_us = TT_SPI56_DEFAULT_TIMEOUT_US;
    dev->cs_hold_us      = (999999u + sclk_hz) / sclk_hz;
    if (dev->cs_hold_us < 1u) {
        dev->cs_hold_us = 1u;
    }

    /* Drive spi_cs_n via software GPIO so CS stays asserted across all 56 SCLK cycles */
    gpio_init(pin_cs_n);
    gpio_put(pin_cs_n, 1);
#ifdef GPIO_OUT
    gpio_set_dir(pin_cs_n, GPIO_OUT);
#else
    gpio_set_dir(pin_cs_n, true);
#endif

    pio_sm_config c = pio_get_default_sm_config();
    /* 3 PIO instructions: out [1], nop, in (4 PIO cycles per SCLK bit) */
    sm_config_set_wrap(&c, offset, offset + 2u);
    sm_config_set_sideset(&c, 1, false, false);
    sm_config_set_out_pins(&c, pin_mosi, 1);
    sm_config_set_in_pins(&c, pin_miso);
    sm_config_set_sideset_pins(&c, pin_sclk);

    /* Shift MSB-first (shift_right = false) with 8-bit autopull/autopush */
    sm_config_set_out_shift(&c, false, true, 8);
    sm_config_set_in_shift(&c, false, true, 8);

    float clkdiv = (float)((double)clock_get_hz(clk_sys) / (4.0 * (double)sclk_hz));
    if (clkdiv < 1.0f) {
        clkdiv = 1.0f;
    }
    sm_config_set_clkdiv(&c, clkdiv);

    uint32_t out_mask = (UINT32_C(1) << pin_sclk) | (UINT32_C(1) << pin_mosi);
    uint32_t all_mask = out_mask | (UINT32_C(1) << pin_miso);

    pio_gpio_init(pio, pin_sclk);
    pio_gpio_init(pio, pin_mosi);
    pio_gpio_init(pio, pin_miso);
    pio_sm_set_pins_with_mask(pio, sm, 0u, out_mask);
    pio_sm_set_pindirs_with_mask(pio, sm, out_mask, all_mask);

    pio_sm_init(pio, sm, offset, &c);
    pio_sm_clear_fifos(pio, sm);
    pio_sm_set_enabled(pio, sm, true);
    return SPI56_STATUS_OK;
}

/* Execute one 56-bit (7-byte) SPI Mode 0 frame */
uint8_t tt_apb_xfer56(const tt_spi56_t *dev, bool write, int32_t reg_idx,
                      uint32_t wdata, uint32_t *rdata_out) {
    if (dev == NULL || reg_idx < 0 || reg_idx > REG_IDX_MAX_VALID) {
        return SPI56_STATUS_EINVAL;
    }

    uint8_t cmd = (uint8_t)((write ? 0x80u : 0x00u) | ((uint8_t)reg_idx));
    uint8_t tx[7] = {
        cmd,
        0x00u,
        (uint8_t)(wdata >> 24),
        (uint8_t)(wdata >> 16),
        (uint8_t)(wdata >> 8),
        (uint8_t)(wdata),
        0x00u
    };
    uint8_t rx[7] = {0};

    uint32_t limit_us = (dev->xfer_timeout_us > 0u) ? dev->xfer_timeout_us : TT_SPI56_DEFAULT_TIMEOUT_US;
    uint32_t hold_us  = (dev->cs_hold_us > 0u) ? dev->cs_hold_us : 1u;
    uint64_t deadline_us = time_us_64() + (uint64_t)limit_us;

    gpio_put(dev->pin_cs_n, 0);
    sleep_us(hold_us);

    for (size_t i = 0u; i < 7u; i++) {
        if (!pio_spi_byte_nb(dev->pio, dev->sm, tx[i], &rx[i], deadline_us)) {
            pio_sm_clear_fifos(dev->pio, dev->sm);
            pio_sm_restart(dev->pio, dev->sm);
            gpio_put(dev->pin_cs_n, 1);
            sleep_us(hold_us);
            return SPI56_STATUS_TIMEOUT;
        }
    }

    sleep_us(hold_us);
    gpio_put(dev->pin_cs_n, 1);
    sleep_us(hold_us);

    if (rdata_out != NULL) {
        *rdata_out = ((uint32_t)rx[2] << 24)
                   | ((uint32_t)rx[3] << 16)
                   | ((uint32_t)rx[4] << 8)
                   | ((uint32_t)rx[5]);
    }
    return rx[6];
}

/* Start a non-blocking 56-bit SPI transaction using paired TX/RX DMA channels */
uint8_t tt_apb_xfer56_dma_start(tt_spi56_dma_ctx_t *ctx, const tt_spi56_t *dev,
                                int dma_tx_chan, int dma_rx_chan,
                                bool write, int32_t reg_idx, uint32_t wdata) {
    if (ctx == NULL || dev == NULL || dma_tx_chan < 0 || dma_rx_chan < 0 ||
        dma_tx_chan == dma_rx_chan || reg_idx < 0 || reg_idx > REG_IDX_MAX_VALID) {
        return SPI56_STATUS_EINVAL;
    }

    uint8_t cmd = (uint8_t)((write ? 0x80u : 0x00u) | ((uint8_t)reg_idx));
    ctx->dev         = dev;
    ctx->dma_tx_chan = dma_tx_chan;
    ctx->dma_rx_chan = dma_rx_chan;
    ctx->tx_words[0] = ((uint32_t)cmd) << 24;
    ctx->tx_words[1] = 0u;
    ctx->tx_words[2] = ((wdata >> 24) & 0xFFu) << 24;
    ctx->tx_words[3] = ((wdata >> 16) & 0xFFu) << 24;
    ctx->tx_words[4] = ((wdata >> 8)  & 0xFFu) << 24;
    ctx->tx_words[5] = (wdata & 0xFFu) << 24;
    ctx->tx_words[6] = 0u;
    for (size_t i = 0u; i < 7u; i++) {
        ctx->rx_words[i] = 0u;
    }

    uint32_t limit_us = (dev->xfer_timeout_us > 0u) ? dev->xfer_timeout_us : TT_SPI56_DEFAULT_TIMEOUT_US;
    ctx->deadline_us = time_us_64() + (uint64_t)limit_us;
    ctx->in_flight   = true;

    dma_channel_config c_rx = dma_channel_get_default_config((uint)dma_rx_chan);
    channel_config_set_transfer_data_size(&c_rx, DMA_SIZE_32);
    channel_config_set_read_increment(&c_rx, false);
    channel_config_set_write_increment(&c_rx, true);
    channel_config_set_dreq(&c_rx, pio_get_dreq(dev->pio, dev->sm, false));

    dma_channel_config c_tx = dma_channel_get_default_config((uint)dma_tx_chan);
    channel_config_set_transfer_data_size(&c_tx, DMA_SIZE_32);
    channel_config_set_read_increment(&c_tx, true);
    channel_config_set_write_increment(&c_tx, false);
    channel_config_set_dreq(&c_tx, pio_get_dreq(dev->pio, dev->sm, true));

    uint32_t hold_us = (dev->cs_hold_us > 0u) ? dev->cs_hold_us : 1u;
    gpio_put(dev->pin_cs_n, 0);
    sleep_us(hold_us);
    dma_channel_configure((uint)dma_rx_chan, &c_rx, ctx->rx_words, &dev->pio->rxf[dev->sm], 7u, true);
    dma_channel_configure((uint)dma_tx_chan, &c_tx, &dev->pio->txf[dev->sm], ctx->tx_words, 7u, true);
    return SPI56_STATUS_OK;
}

bool tt_apb_xfer56_dma_is_busy(const tt_spi56_dma_ctx_t *ctx) {
    if (ctx == NULL || !ctx->in_flight) {
        return false;
    }
    return dma_channel_is_busy((uint)ctx->dma_rx_chan) || dma_channel_is_busy((uint)ctx->dma_tx_chan);
}

uint8_t tt_apb_xfer56_dma_finish(tt_spi56_dma_ctx_t *ctx, uint32_t *rdata_out) {
    if (ctx == NULL || !ctx->in_flight || ctx->dev == NULL) {
        return SPI56_STATUS_EINVAL;
    }
    uint32_t hold_us = (ctx->dev->cs_hold_us > 0u) ? ctx->dev->cs_hold_us : 1u;
    while (tt_apb_xfer56_dma_is_busy(ctx)) {
        if (time_us_64() >= ctx->deadline_us) {
            dma_channel_abort((uint)ctx->dma_tx_chan);
            dma_channel_abort((uint)ctx->dma_rx_chan);
            pio_sm_clear_fifos(ctx->dev->pio, ctx->dev->sm);
            pio_sm_restart(ctx->dev->pio, ctx->dev->sm);
            gpio_put(ctx->dev->pin_cs_n, 1);
            sleep_us(hold_us);
            ctx->in_flight = false;
            return SPI56_STATUS_TIMEOUT;
        }
    }
    /* Hold CS_n until the 56th SCLK falling edge settles */
    sleep_us(hold_us);
    gpio_put(ctx->dev->pin_cs_n, 1);
    sleep_us(hold_us);
    ctx->in_flight = false;

    if (rdata_out != NULL) {
        *rdata_out = ((ctx->rx_words[2] & 0xFFu) << 24)
                   | ((ctx->rx_words[3] & 0xFFu) << 16)
                   | ((ctx->rx_words[4] & 0xFFu) << 8)
                   | (ctx->rx_words[5] & 0xFFu);
    }
    return (uint8_t)(ctx->rx_words[6] & 0xFFu);
}

uint8_t tt_apb_write(const tt_spi56_t *dev, int32_t reg_idx, uint32_t wdata) {
    return tt_apb_xfer56(dev, true, reg_idx, wdata, NULL);
}

uint8_t tt_apb_read(const tt_spi56_t *dev, int32_t reg_idx, uint32_t *rdata_out) {
    return tt_apb_xfer56(dev, false, reg_idx, 0u, rdata_out);
}

uint8_t tt_uart_soft_reset(const tt_spi56_t *dev) {
    return tt_apb_write(dev, REG_CTRL, CTRL_SOFT_RST);
}

/* Compute Q12.4 BAUD divider and verify relative baud error <= 2.0% */
uint16_t tt_uart_calc_baud(uint32_t f_pclk_hz, uint32_t baud) {
    if (baud == 0u || f_pclk_hz == 0u) {
        return 0u;
    }
    uint64_t q = (2ULL * (uint64_t)f_pclk_hz + (uint64_t)baud) / (2ULL * (uint64_t)baud);
    if (q == 0ULL) {
        return 0u;
    }
    uint64_t div_int  = q / 16ULL;
    uint64_t div_frac = q % 16ULL;
    if (div_int < 1ULL || div_int > 4095ULL) {
        return 0u;
    }
    /* Verify |f_pclk - baud * q| / (baud * q) <= 2% */
    uint64_t target_prod = (uint64_t)baud * q;
    uint64_t diff = ((uint64_t)f_pclk_hz >= target_prod)
                  ? ((uint64_t)f_pclk_hz - target_prod)
                  : (target_prod - (uint64_t)f_pclk_hz);
    if (diff * (uint64_t)TT_UART_MAX_BAUD_ERR_DEN > target_prod * (uint64_t)TT_UART_MAX_BAUD_ERR_NUM) {
        return 0u;
    }
    return (uint16_t)(((div_frac & 0xFULL) << 12) | (div_int & 0xFFFULL));
}

uint8_t tt_uart_wait_idle(const tt_spi56_t *dev) {
    if (dev == NULL) {
        return SPI56_STATUS_EINVAL;
    }

    uint32_t stat  = 0u;
    uint32_t tries = 0u;
    for (tries = 0u; tries < TT_UART_IDLE_POLL_MAX; tries++) {
        uint8_t rd_st = tt_apb_read(dev, REG_STAT, &stat);
        if (rd_st != SPI56_STATUS_OK) {
            return rd_st;
        }
        if (((stat & STAT_TX_DONE) != 0u) && ((stat & STAT_RX_BUSY) == 0u)) {
            return SPI56_STATUS_OK;
        }
        sleep_us(1);
    }
    return SPI56_STATUS_TIMEOUT;
}

uint8_t tt_uart_configure(const tt_spi56_t *dev, uint32_t f_pclk_hz, uint32_t baud,
                          uint8_t data_bits, uint8_t parity_flags, uint8_t stop_bits) {
    uint16_t baud_reg = tt_uart_calc_baud(f_pclk_hz, baud);
    if (dev == NULL || baud_reg == 0u || data_bits < 5u || data_bits > 8u ||
        (stop_bits != 1u && stop_bits != 2u) ||
        (parity_flags != CFG_PARITY_NONE && parity_flags != CFG_PARITY_ODD && parity_flags != CFG_PARITY_EVEN)) {
        return SPI56_STATUS_EINVAL;
    }
    uint32_t cfg = ((uint32_t)(data_bits - 5u) & 0x3u)
                 | ((stop_bits == 2u) ? 0x04u : 0x00u)
                 | ((uint32_t)parity_flags & 0x18u);

    uint8_t idle_st = tt_uart_wait_idle(dev);
    if (idle_st != SPI56_STATUS_OK) {
        return idle_st;
    }
    /* Mask RX via CFG_RX_DIS while updating BAUD to avoid E4 pslverr on async RX activity */
    uint8_t st = tt_apb_write(dev, REG_CFG, cfg | CFG_RX_DIS);
    if (st != SPI56_STATUS_OK) {
        return st;
    }
    idle_st = tt_uart_wait_idle(dev);
    if (idle_st != SPI56_STATUS_OK) {
        return idle_st;
    }
    st = tt_apb_write(dev, REG_BAUD, baud_reg);
    if (st != SPI56_STATUS_OK) {
        return st;
    }
    return tt_apb_write(dev, REG_CFG, cfg);
}

uint8_t tt_uart_send_byte(const tt_spi56_t *dev, uint8_t tx_byte) {
    if (dev == NULL) {
        return SPI56_STATUS_EINVAL;
    }

    uint32_t stat  = 0u;
    uint32_t tries = 0u;
    for (tries = 0u; tries < TT_UART_BYTE_POLL_MAX; tries++) {
        uint8_t rd_st = tt_apb_read(dev, REG_STAT, &stat);
        if (rd_st != SPI56_STATUS_OK) {
            return rd_st;
        }
        if ((stat & STAT_TX_DONE) != 0u) {
            break;
        }
        sleep_us(1);
    }
    if (tries == TT_UART_BYTE_POLL_MAX) {
        return SPI56_STATUS_TIMEOUT;
    }

    uint8_t st = tt_apb_write(dev, REG_TXDATA, (uint32_t)tx_byte);
    if (st != SPI56_STATUS_OK) {
        return st;
    }
    return tt_apb_write(dev, REG_CTRL, CTRL_START_TX);
}

uint8_t tt_uart_recv_byte(const tt_spi56_t *dev, uint8_t *rx_byte_out) {
    if (dev == NULL || rx_byte_out == NULL) {
        return SPI56_STATUS_EINVAL;
    }

    uint32_t stat  = 0u;
    uint32_t tries = 0u;
    for (tries = 0u; tries < TT_UART_BYTE_POLL_MAX; tries++) {
        uint8_t rd_st = tt_apb_read(dev, REG_STAT, &stat);
        if (rd_st != SPI56_STATUS_OK) {
            return rd_st;
        }
        if ((stat & STAT_RX_DONE) != 0u) {
            break;
        }
        sleep_us(1);
    }
    if (tries == TT_UART_BYTE_POLL_MAX) {
        return SPI56_STATUS_TIMEOUT;
    }

    uint32_t rdata = 0u;
    uint8_t st = tt_apb_read(dev, REG_RXDATA, &rdata);
    if (st != SPI56_STATUS_OK) {
        return st;
    }
    *rx_byte_out = (uint8_t)(rdata & 0xFFu);
    return SPI56_STATUS_OK;
}

/* Lock-free RX ring buffer helpers for GPIO IRQ handling */
void tt_uart_ring_init(tt_uart_ring_t *r) {
    if (r == NULL) {
        return;
    }
    r->head         = 0u;
    r->tail         = 0u;
    r->overflow_cnt = 0u;
    r->irq_events   = 0u;
    r->err_events   = 0u;
}

bool tt_uart_ring_push(tt_uart_ring_t *r, uint8_t byte_val) {
    if (r == NULL) {
        return false;
    }
    uint32_t next_head = (r->head + 1u) & (TT_UART_RING_CAP - 1u);
    if (next_head == r->tail) {
        r->overflow_cnt++;
        return false;
    }
    r->buf[r->head] = byte_val;
    r->head = next_head;
    return true;
}

bool tt_uart_ring_pop(tt_uart_ring_t *r, uint8_t *byte_out) {
    if (r == NULL || byte_out == NULL || r->head == r->tail) {
        return false;
    }
    *byte_out = r->buf[r->tail];
    r->tail = (r->tail + 1u) & (TT_UART_RING_CAP - 1u);
    return true;
}

uint32_t tt_uart_ring_count(const tt_uart_ring_t *r) {
    if (r == NULL) {
        return 0u;
    }
    return (r->head - r->tail) & (TT_UART_RING_CAP - 1u);
}

uint8_t tt_uart_irq_service(const tt_spi56_t *dev, tt_uart_ring_t *rx_ring) {
    if (dev == NULL || rx_ring == NULL) {
        return SPI56_STATUS_EINVAL;
    }
    rx_ring->irq_events++;
    uint32_t stat = 0u;
    uint8_t st = tt_apb_read(dev, REG_STAT, &stat);
    if (st != SPI56_STATUS_OK) {
        return st;
    }
    if ((stat & (STAT_PARITY_ERR | STAT_FRAME_ERR | STAT_OVERRUN)) != 0u) {
        rx_ring->err_events++;
    }
    if ((stat & STAT_RX_DONE) != 0u) {
        uint32_t rdata = 0u;
        st = tt_apb_read(dev, REG_RXDATA, &rdata);
        if (st != SPI56_STATUS_OK) {
            return st;
        }
        (void)tt_uart_ring_push(rx_ring, (uint8_t)(rdata & 0xFFu));
    }
    return SPI56_STATUS_OK;
}

/* Deassert rst_n synchronously during the low phase of clk */
void tt_hw_sync_reset(uint pin_clk, uint pin_rst_n, uint32_t hold_cycles) {
    if (hold_cycles < 2u) {
        hold_cycles = 2u;
    }
    gpio_put(pin_clk, 0);
    gpio_put(pin_rst_n, 0);
    sleep_us(1);
    for (uint32_t i = 0u; i < hold_cycles; i++) {
        gpio_put(pin_clk, 1);
        sleep_us(1);
        gpio_put(pin_clk, 0);
        sleep_us(1);
    }
    /* Release rst_n = 1 while clk = 0 */
    gpio_put(pin_rst_n, 1);
    sleep_us(1);
    gpio_put(pin_clk, 1);
    sleep_us(1);
    gpio_put(pin_clk, 0);
    sleep_us(1);
}

/* Clear scan state with synchronous reset before returning test_mode to 0 */
void tt_dft_safe_exit_to_functional(const tt_dft_ate_pins_t *pins, uint32_t reset_cycles) {
    if (pins == NULL) {
        return;
    }
    gpio_put(pins->pin_scan_en, 0);
    gpio_put(pins->pin_scan_in, 0);
    gpio_put(pins->pin_loc_icg_en, 0);
    tt_hw_sync_reset(pins->pin_clk, pins->pin_rst_n, (reset_cycles < 2u) ? 2u : reset_cycles);
    gpio_put(pins->pin_test_mode, 0);
}

/* Shift and compare a batch of 181-bit scan vectors; returns bit mismatch count */
uint32_t tt_dft_run_scan_suite(const tt_dft_ate_pins_t *pins,
                               const tt_dft_scan_vec_t *vecs,
                               size_t n_vecs) {
    if (pins == NULL || vecs == NULL || n_vecs == 0u) {
        return 0xFFFFFFFFu;
    }
    uint32_t mismatches = 0u;
    gpio_put(pins->pin_test_mode, 1);
    for (size_t v = 0u; v < n_vecs; v++) {
        gpio_put(pins->pin_loc_icg_en, vecs[v].loc_icg_override ? 1 : 0);
        /* 1. Shift 181 bits into scan_in (scan_en = 1) */
        gpio_put(pins->pin_scan_en, 1);
        sleep_us(1);
        for (int b = (int)TT_DFT_CHAIN_LEN - 1; b >= 0; b--) {
            uint8_t bit_in = (uint8_t)((vecs[v].scan_in[b >> 3] >> (b & 7)) & 1u);
            gpio_put(pins->pin_scan_in, bit_in);
            sleep_us(1);
            gpio_put(pins->pin_clk, 1);
            sleep_us(1);
            gpio_put(pins->pin_clk, 0);
            sleep_us(1);
        }
        /* 2. Single functional capture clock (scan_en = 0) */
        gpio_put(pins->pin_scan_en, 0);
        sleep_us(1);
        gpio_put(pins->pin_clk, 1);
        sleep_us(1);
        gpio_put(pins->pin_clk, 0);
        sleep_us(1);

        /* 3. Shift out and compare 181 captured bits on scan_out (scan_en = 1) */
        gpio_put(pins->pin_scan_en, 1);
        sleep_us(1);
        for (int b = (int)TT_DFT_CHAIN_LEN - 1; b >= 0; b--) {
            uint8_t act_bit = gpio_get(pins->pin_scan_out) ? 1u : 0u;
            uint8_t exp_bit = (uint8_t)((vecs[v].exp_cap[b >> 3] >> (b & 7)) & 1u);
            if (act_bit != exp_bit) {
                mismatches++;
            }
            gpio_put(pins->pin_scan_in, 0);
            sleep_us(1);
            gpio_put(pins->pin_clk, 1);
            sleep_us(1);
            gpio_put(pins->pin_clk, 0);
            sleep_us(1);
        }
    }
    tt_dft_safe_exit_to_functional(pins, 2u);
    return mismatches;
}

/* Sweep test frequencies in ascending order and record max passing frequency */
bool tt_dft_shmoo_sweep_fmax(const uint32_t *freqs_hz,
                             size_t n_freqs,
                             tt_shmoo_probe_fn_t probe_fn,
                             void *user_ctx,
                             tt_shmoo_result_t *res_out) {
    if (freqs_hz == NULL || n_freqs == 0u || probe_fn == NULL || res_out == NULL) {
        return false;
    }
    res_out->max_pass_hz   = 0u;
    res_out->first_fail_hz = 0u;
    res_out->points_tested = 0u;
    res_out->points_passed = 0u;
    for (size_t i = 0u; i < n_freqs; i++) {
        uint32_t f = freqs_hz[i];
        res_out->points_tested++;
        if (probe_fn(f, user_ctx)) {
            res_out->points_passed++;
            if (f > res_out->max_pass_hz) {
                res_out->max_pass_hz = f;
            }
        } else if (res_out->first_fail_hz == 0u) {
            res_out->first_fail_hz = f;
        }
    }
    return res_out->points_passed > 0u;
}

/* Map a failing scan chain index (0..180) to its clock-gating cluster */
const char *tt_dft_diagnose_subsystem(uint32_t scan_bit_idx) {
    if (scan_bit_idx >= TT_DFT_CHAIN_LEN) {
        return "OUT_OF_RANGE";
    }
    if (scan_bit_idx >= 177u) {
        return "RAW_CLK_DOMAIN_TAIL (tick/pslverr/rx_edge)";
    }
    if (scan_bit_idx < 25u) {
        return "ICG_CLUSTER_0_UART_TX_OR_CTRL";
    }
    if (scan_bit_idx < 72u) {
        return "ICG_CLUSTER_1_APB_REGS";
    }
    if (scan_bit_idx < 121u) {
        return "ICG_CLUSTER_2_SPI2APB_BRIDGE";
    }
    return "ICG_CLUSTER_3_UART_RX_OR_BAUD";
}
