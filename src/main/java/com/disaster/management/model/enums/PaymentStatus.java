package com.disaster.management.model.enums;

/**
 * Enumeration for Donation Payment Status
 * Tracks the lifecycle of a donation payment
 */
public enum PaymentStatus {
    PENDING,        // Payment initiated but not confirmed
    SUCCESS,        // Payment completed successfully
    FAILED          // Payment could not be completed
}
