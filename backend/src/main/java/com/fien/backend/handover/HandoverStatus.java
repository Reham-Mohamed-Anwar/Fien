package com.fien.backend.handover;

public enum HandoverStatus {
    /** The finder confirmed the handover and waits for the receiver. */
    PENDING,
    /** Both sides confirmed that the item was returned. */
    COMPLETED,
    /** The receiver did not confirm; the finder may send a new request. */
    CANCELLED
}
