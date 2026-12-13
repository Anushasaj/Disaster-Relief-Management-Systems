package com.disaster.management.model.enums;

/**
 * Enumeration for Request Priority
 * Indicates how urgently a resource request needs to be handled
 */
public enum Priority {
    LOW,            // Can be handled in normal course
    MEDIUM,         // Needs attention soon
    HIGH,           // Needs prompt handling
    URGENT          // Needs immediate handling
}
