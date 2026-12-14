package com.eventhub.parkspotserver.controller;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class HealthController {
    // check if the server is available
    @GetMapping("/health")
    public String checkHealth() {
        return "OK";
    }
}
