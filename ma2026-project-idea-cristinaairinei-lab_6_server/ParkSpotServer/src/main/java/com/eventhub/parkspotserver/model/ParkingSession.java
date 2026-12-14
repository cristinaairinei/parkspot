package com.eventhub.parkspotserver.model;

//structure of data that the server will work with

public record ParkingSession( //record for saving and transferring data (immutable fields)
    String id, //the server generates the unique id
    String name,
    String address,
    double latitude,
    double longitude,
    String parkingType,
    String startTime,
    String endTime,
    String notes
) { //auto-generated constructor & methods like equals, hashCode, toString
}
