package com.eventhub.parkspotserver.service;

import com.eventhub.parkspotserver.model.ParkingSession;
import com.eventhub.parkspotserver.repository.ParkingRepository;
import com.eventhub.parkspotserver.websocket.ParkingWebSocketHandler;
import org.springframework.stereotype.Service;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import tools.jackson.databind.ObjectMapper;

import java.util.List;
import java.util.Map;
import java.util.NoSuchElementException;

//logic of the application & validation of data
@Service
public class ParkingService {

    private final ParkingRepository repository;
    private final ParkingWebSocketHandler websocket; //for notif to connected clients
    private final ObjectMapper objectMapper; //converting java objects to json
    private static final Logger logger = LoggerFactory.getLogger(ParkingService.class);

    public ParkingService( //dependency injection
                           // constructorul primeste cele 3 obiecte  furnizate de Spring,de care are nevoie
        ParkingRepository repository,
        ParkingWebSocketHandler websocket,
        ObjectMapper objectMapper) {

        this.repository = repository;
        this.websocket = websocket;
        this.objectMapper = objectMapper;
    }


    public List<ParkingSession> getAll() {
        logger.info("Reading all parkings");
        return repository.getAll();
    }


    public ParkingSession add(ParkingSession parking) {
        validate(parking);
        ParkingSession created = repository.add(parking);
        logger.info("Parking created: {}", created.id());
        notifyClients("CREATE", created); // notify connected clients through websocket
        return created; //to the controller
    }


    public ParkingSession update(String id, ParkingSession parking) {
        validate(parking);
        int result = repository.update(id, parking);
        if (result == 0) {throw new NoSuchElementException("Parking not found");}

        ParkingSession updated = new ParkingSession(
            id,
            parking.name(),
            parking.address(),
            parking.latitude(),
            parking.longitude(),
            parking.parkingType(),
            parking.startTime(),
            parking.endTime(),
            parking.notes()
        );

        logger.info("Parking updated: {}", id);
        notifyClients("UPDATE", updated);
        return updated;
    }



    public void delete(String id) {
        int result = repository.delete(id);
        if (result == 0) {logger.info("Parking already deleted or not found: {}", id);
            return;
        }

        logger.info("Parking deleted: {}", id);
        notifyClients("DELETE", id);
    }


    // send websocket notification
    private void notifyClients(String action, Object data) {
        try {
            String message = objectMapper.writeValueAsString(Map.of("action", action, "data", data));
    //serialization: from java object to a string in json format
            websocket.broadcast(message); //to all clients
            logger.info("WebSocket notification: {}", action);

        } catch (Exception e) {
            logger.error("Could not send notification", e);
        }
    }

    // validate parking data (the invalid data can be from diff clients)
    private void validate(ParkingSession parking) {
        if (parking.name() == null || parking.name().isBlank()) {
            throw new IllegalArgumentException("Parking name is required");
        }

        if (parking.address() == null || parking.address().isBlank()) {
            throw new IllegalArgumentException("Address is required");
        }

        if (!"Free".equals(parking.parkingType()) && !"Paid".equals(parking.parkingType())) {
            throw new IllegalArgumentException("Invalid parking type");
        }

        if (parking.startTime() == null || parking.startTime().isBlank()) {
            throw new IllegalArgumentException("Start time is required");
        }
    }
}
