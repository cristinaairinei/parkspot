package com.eventhub.parkspotserver.repository;

import com.eventhub.parkspotserver.model.ParkingSession;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.UUID;


@Repository //spring will create an instance of this class and inject it into other classes
public class ParkingRepository {

    private final JdbcTemplate jdbc; // database connection helper
    public ParkingRepository(JdbcTemplate jdbc) {this.jdbc = jdbc;} //dependency injection

    public List<ParkingSession> getAll() { //list of parking session objects
        return jdbc.query("SELECT * FROM parkings", (rs, rowNum) -> //lambda converts each row
            // into a ParkingSession object
            new ParkingSession(
                rs.getString("id"),
                rs.getString("name"),
                rs.getString("address"),
                rs.getDouble("latitude"),
                rs.getDouble("longitude"),
                rs.getString("parking_type"),
                rs.getString("start_time"),
                rs.getString("end_time"),
                rs.getString("notes")
            )
        );
    }



    public ParkingSession add(ParkingSession parking) { //data from client
        String id = UUID.randomUUID().toString(); //+ generate_id from server
        jdbc.update("""
                INSERT INTO parkings
                (id, name, address, latitude, longitude,
                parking_type, start_time, end_time, notes)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
                """,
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

        return new ParkingSession(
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
    }



    public int update(String id, ParkingSession parking) {
        return jdbc.update("""
                UPDATE parkings
                SET name = ?, address = ?, latitude = ?,
                longitude = ?, parking_type = ?,
                start_time = ?, end_time = ?, notes = ?
                WHERE id = ?
                """,
            parking.name(),
            parking.address(),
            parking.latitude(),
            parking.longitude(),
            parking.parkingType(),
            parking.startTime(),
            parking.endTime(),
            parking.notes(),
            id
        );
    }



    public int delete(String id) {
        return jdbc.update(
            "DELETE FROM parkings WHERE id = ?", id
        );
    }
}
