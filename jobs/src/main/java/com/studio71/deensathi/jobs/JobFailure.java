package com.studio71.deensathi.jobs;

/** Something a person has to look at; the message says what. Never holds secrets. */
public class JobFailure extends RuntimeException {
    public JobFailure(String message) {
        super(message);
    }
}
