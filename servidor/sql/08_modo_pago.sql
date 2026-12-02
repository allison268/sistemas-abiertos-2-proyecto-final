-- Marca cada orden de PayPal como de pruebas (sandbox) o de dinero real (live).
-- Las órdenes que ya existen se hicieron en el sandbox, por eso ese es el valor por defecto.
-- El servidor guarda 'live' o 'sandbox' en cada orden nueva.
-- Correr UNA sola vez: si la columna ya existe, MySQL avisa y no cambia nada.
ALTER TABLE pagos_paypal
  ADD COLUMN modo ENUM('sandbox','live') NOT NULL DEFAULT 'sandbox' AFTER monto_usd;
