/**
 * Payment domain. Owns {@code payment_order} and {@code payment_notify_inbox}.
 *
 * <p>WeChat notifications and active status queries must converge on one payment-success
 * confirmation entry point. See {@code docs/invariants.md} INV-07.</p>
 */
package com.example.express.payment;
