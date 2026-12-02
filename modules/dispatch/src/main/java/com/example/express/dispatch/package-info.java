/**
 * Dispatch domain. Owns {@code dispatch_order} and {@code rider_offer}.
 *
 * <p>Dispatch task creation is idempotent by order number; rider acceptance is decided by
 * a conditional update so only one offer can win. See {@code docs/invariants.md} INV-14/15.</p>
 */
package com.example.express.dispatch;
