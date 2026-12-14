package com.eventhub.parkspotserver.controller;

import com.eventhub.parkspotserver.model.ParkingSession;
import com.eventhub.parkspotserver.service.ParkingService;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;
//http requests from client & responses from server
@RestController //obj automat in json format
@RequestMapping("/parkings")

public class ParkingController {
    private final ParkingService service;

    public ParkingController(ParkingService service) {
        this.service = service; //dependency injection
    }

    @GetMapping //200
    public List<ParkingSession> getAll() {
        return service.getAll();
    }


    @PostMapping
    @ResponseStatus(HttpStatus.CREATED) //201 created
    public ParkingSession add(@RequestBody ParkingSession parking) {
        return service.add(parking);
        //deserialization from json http request data to java obj
    }


    @PutMapping("/{id}") //200
    public ParkingSession update(@PathVariable String id, @RequestBody ParkingSession parking) {
        //extract the val from the url path & the data from the json request body-> java obj
        return service.update(id, parking);
    }


    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT) //204 no content
    public void delete(@PathVariable String id) {
        service.delete(id);
    }
}
