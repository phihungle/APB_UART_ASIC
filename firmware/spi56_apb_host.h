/*
 * Pico C11 SDK host driver for tt_um_hust_apb_uart (RP2040 / RP2350).
 * Supports blocking and dual-DMA 56-bit SPI Mode 0 APB4 transactions,
 * IRQ-driven RX ring buffering, Q12.4 baud divider calculation, and
 * board-level 181-bit DFT scan chain testing.
 */
#ifndef SPI56_APB_HOST_H
#define SPI56_APB_HOST_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
#include "pico/stdlib.h"
#include "hardware/pio.h"
#include "hardware/clocks.h"
#include "hardware/dma.h"

#ifdef __cplusplus
extern "C" {
#endif

/* 4-bit register word index (paddr[5:2]) */
#define REG_TXDATA                   0
#define REG_RXDATA                   1
#define REG_CFG                      2
#define REG_CTRL                     3
#define REG_STAT                     4
#define REG_BAUD                     5
#define REG_IER                      6
#define REG_IDX_MAX_VALID            15  /* 0..6 mapped registers, 7..15 reserved */

/* Status byte B6 flags and host driver return codes */
#define SPI56_STATUS_OK              0x00u
#define SPI56_STATUS_PSLVERR         0x01u
#define SPI56_STATUS_CMD_ERR         0x02u
#define SPI56_STATUS_BUSY            0xFDu
#define SPI56_STATUS_TIMEOUT         0xFEu
#define SPI56_STATUS_EINVAL          0xFFu

/* CFG register bitfields (offset 0x008) */
#define CFG_DATA_5BITS               0x00u
#define CFG_DATA_6BITS               0x01u
#define CFG_DATA_7BITS               0x02u
#define CFG_DATA_8BITS               0x03u
#define CFG_STOP_1BIT                0x00u
#define CFG_STOP_2BITS               0x04u
#define CFG_PARITY_NONE              0x00u
#define CFG_PARITY_ODD               0x08u
#define CFG_PARITY_EVEN              0x18u
#define CFG_TX_DIS                   0x20u
#define CFG_RX_DIS                   0x40u

/* CTRL register bitfields (offset 0x00C, write-action / reads 0) */
#define CTRL_START_TX                0x0001u
#define CTRL_SOFT_RST                0x0100u

/* STAT register bitfields (offset 0x010, read-only) */
#define STAT_TX_DONE                 0x01u
#define STAT_RX_DONE                 0x02u
#define STAT_PARITY_ERR              0x04u
#define STAT_RX_BUSY                 0x08u
#define STAT_TX_DIS                  0x10u
#define STAT_RX_DIS                  0x20u
#define STAT_FRAME_ERR               0x40u
#define STAT_OVERRUN                 0x80u

/* IER register bitfields (offset 0x018) */
#define IER_TX_DONE_IE               0x01u
#define IER_RX_DONE_IE               0x02u
#define IER_ERR_IE                   0x04u

/* SCLK limit (<= f_pclk / 10 = 2.5 MHz @ 25 MHz) and polling/scan parameters */
#define TT_SPI56_MAX_SCLK_HZ         2500000u
#define TT_SPI56_DEFAULT_TIMEOUT_US  5000u
#define TT_UART_IDLE_POLL_MAX        10000u
#define TT_UART_BYTE_POLL_MAX        100000u
#define TT_UART_MAX_BAUD_ERR_NUM     2u   /* 2% max baud rate error */
#define TT_UART_MAX_BAUD_ERR_DEN     100u
#define TT_UART_RING_CAP             64u  /* Power of two */
#define TT_DFT_CHAIN_LEN             181u
#define TT_DFT_CHAIN_BYTES           23u  /* ceil(181 / 8) = 23 bytes */

typedef struct {
    PIO      pio;
    uint     sm;
    uint     pin_cs_n;
    uint32_t xfer_timeout_us;
    uint32_t cs_hold_us;
} tt_spi56_t;

/* Non-blocking SPI-56 dual-DMA transfer context */
typedef struct {
    const tt_spi56_t *dev;
    int               dma_tx_chan;
    int               dma_rx_chan;
    uint32_t          tx_words[7];
    uint32_t          rx_words[7];
    uint64_t          deadline_us;
    bool              in_flight;
} tt_spi56_dma_ctx_t;

/* Lock-free single-producer / single-consumer RX ring buffer */
typedef struct {
    uint8_t           buf[TT_UART_RING_CAP];
    volatile uint32_t head;
    volatile uint32_t tail;
    volatile uint32_t overflow_cnt;
    volatile uint32_t irq_events;
    volatile uint32_t err_events;
} tt_uart_ring_t;

/* Pin mapping for board-level DFT scan testing */
typedef struct {
    uint pin_clk;
    uint pin_rst_n;
    uint pin_test_mode;
    uint pin_scan_en;
    uint pin_scan_in;
    uint pin_scan_out;
    uint pin_loc_icg_en;
} tt_dft_ate_pins_t;

/* Packed 181-bit scan test vector */
typedef struct {
    uint8_t scan_in[TT_DFT_CHAIN_BYTES];
    uint8_t exp_cap[TT_DFT_CHAIN_BYTES];
    uint8_t loc_icg_override;
} tt_dft_scan_vec_t;

/* Blocking SPI-56 APB4 & UART helper API */
uint8_t  tt_spi56_sm_init(tt_spi56_t *dev, PIO pio, uint sm, uint offset,
                          uint pin_cs_n, uint pin_sclk, uint pin_mosi, uint pin_miso,
                          uint32_t sclk_hz);
uint8_t  tt_apb_xfer56(const tt_spi56_t *dev, bool write, int32_t reg_idx,
                       uint32_t wdata, uint32_t *rdata_out);
uint8_t  tt_apb_write(const tt_spi56_t *dev, int32_t reg_idx, uint32_t wdata);
uint8_t  tt_apb_read(const tt_spi56_t *dev, int32_t reg_idx, uint32_t *rdata_out);
uint8_t  tt_uart_soft_reset(const tt_spi56_t *dev);
uint16_t tt_uart_calc_baud(uint32_t f_pclk_hz, uint32_t baud);
uint8_t  tt_uart_wait_idle(const tt_spi56_t *dev);
uint8_t  tt_uart_configure(const tt_spi56_t *dev, uint32_t f_pclk_hz, uint32_t baud,
                           uint8_t data_bits, uint8_t parity_flags, uint8_t stop_bits);
uint8_t  tt_uart_send_byte(const tt_spi56_t *dev, uint8_t tx_byte);
uint8_t  tt_uart_recv_byte(const tt_spi56_t *dev, uint8_t *rx_byte_out);

/* Non-blocking DMA, IRQ ring buffer, synchronous reset, and DFT scan helpers */
uint8_t  tt_apb_xfer56_dma_start(tt_spi56_dma_ctx_t *ctx, const tt_spi56_t *dev,
                                 int dma_tx_chan, int dma_rx_chan,
                                 bool write, int32_t reg_idx, uint32_t wdata);
bool     tt_apb_xfer56_dma_is_busy(const tt_spi56_dma_ctx_t *ctx);
uint8_t  tt_apb_xfer56_dma_finish(tt_spi56_dma_ctx_t *ctx, uint32_t *rdata_out);

void     tt_uart_ring_init(tt_uart_ring_t *r);
bool     tt_uart_ring_push(tt_uart_ring_t *r, uint8_t byte_val);
bool     tt_uart_ring_pop(tt_uart_ring_t *r, uint8_t *byte_out);
uint32_t tt_uart_ring_count(const tt_uart_ring_t *r);
uint8_t  tt_uart_irq_service(const tt_spi56_t *dev, tt_uart_ring_t *rx_ring);

/* Frequency probe callback for board-level Fmax sweep */
typedef bool (*tt_shmoo_probe_fn_t)(uint32_t freq_hz, void *user_ctx);

/* Board-level Fmax sweep result */
typedef struct {
    uint32_t max_pass_hz;
    uint32_t first_fail_hz;
    uint32_t points_tested;
    uint32_t points_passed;
} tt_shmoo_result_t;

void     tt_hw_sync_reset(uint pin_clk, uint pin_rst_n, uint32_t hold_cycles);
void     tt_dft_safe_exit_to_functional(const tt_dft_ate_pins_t *pins, uint32_t reset_cycles);
uint32_t tt_dft_run_scan_suite(const tt_dft_ate_pins_t *pins,
                               const tt_dft_scan_vec_t *vecs,
                               size_t n_vecs);
bool     tt_dft_shmoo_sweep_fmax(const uint32_t *freqs_hz,
                                 size_t n_freqs,
                                 tt_shmoo_probe_fn_t probe_fn,
                                 void *user_ctx,
                                 tt_shmoo_result_t *res_out);
const char *tt_dft_diagnose_subsystem(uint32_t scan_bit_idx);

#ifdef __cplusplus
}
#endif

#endif /* SPI56_APB_HOST_H */
