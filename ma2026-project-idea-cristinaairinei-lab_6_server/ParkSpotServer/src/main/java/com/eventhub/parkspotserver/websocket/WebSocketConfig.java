package com.eventhub.parkspotserver.websocket;

import org.springframework.context.annotation.Configuration;
import org.springframework.web.socket.config.annotation.*;

//config endpoint
@Configuration
@EnableWebSocket
public class WebSocketConfig implements WebSocketConfigurer { //interface implementation

    private final ParkingWebSocketHandler handler;
    public WebSocketConfig(ParkingWebSocketHandler handler) {
        this.handler = handler; //dependency injection
    }

    @Override
    public void registerWebSocketHandlers(WebSocketHandlerRegistry registry) {
        registry.addHandler(handler, "/ws/parkings");
        //when a client connects at the adress->we use a websocket handler to handle the connection
    }
}
