package com.eventhub.parkspotserver.websocket;

import org.springframework.stereotype.Component;
import org.springframework.web.socket.*;
import org.springframework.web.socket.handler.TextWebSocketHandler;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.util.Set;
import java.util.concurrent.CopyOnWriteArraySet;
import java.io.IOException;

//parking service broadcast message->handler->clients
//cum gestionam conexiunea
@Component 
public class ParkingWebSocketHandler extends TextWebSocketHandler {

    private final Set<WebSocketSession> sessions = new CopyOnWriteArraySet<>(); // connected clients
    //thread safety
    //modificarea colecției în siguranță chiar dacă aceasta este parcursă de alt thread
    private static final Logger logger = LoggerFactory.getLogger(ParkingWebSocketHandler.class);

    //metode apelate automat the spring
    @Override
    public void afterConnectionEstablished(WebSocketSession session) {
        sessions.add(session); // add connected client
        logger.info("WebSocket connected: {}", session.getId());
    }

    @Override
    public void afterConnectionClosed(
        WebSocketSession session, CloseStatus status) {
        sessions.remove(session); // remove disconnected client
        logger.info("WebSocket disconnected: {}", session.getId());
    }

    public synchronized void broadcast(String message) { //we broadcast the message to all connected clients
        //synchronized so that we can safely modify the collection while it is being iterated over by another thread
        for (WebSocketSession session : sessions) {
            if (session.isOpen()) {
                try {
                    session.sendMessage(new TextMessage(message));
                } catch (IOException e) {
                    logger.error("WebSocket message failed", e);
                }
            }
        }
    }
}
