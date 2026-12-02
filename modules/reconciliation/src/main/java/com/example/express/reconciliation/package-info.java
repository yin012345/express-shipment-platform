/**
 * Reconciliation domain. Owns reconciliation differences and refund fallback.
 *
 * <p>Compensation must call domain commands, never direct SQL state updates.
 * See {@code docs/invariants.md} INV-03/05.</p>
 */
package com.example.express.reconciliation;
