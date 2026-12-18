# Coverage exclusions for unreachable 3-bit FSM default branches (proven unreachable in dv/formal/apb_uart_core.sby)
coverage exclude -srcfile ../rtl/uart_tx.v -linerange 142-145 -code sb
coverage exclude -srcfile ../rtl/uart_rx.v -linerange 170-171 -code sb
