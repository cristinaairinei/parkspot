# ParkSpot – Smart Parking Assistant

## 1. App Description

ParkSpot is a mobile application that helps drivers keep track of where they parked their cars. Instead of trying to remember the exact parking location, users can save it in the app and easily find it later.

Users can add new parking records, view their parking history, edit saved information, or delete records they no longer need. Each parking record contains details such as the parking name, address, date and time, parking type, and additional notes.

The app also allows users to save their current location using GPS and see the saved parking spot on a map. This can be especially useful when parking in unfamiliar places or large parking areas.

ParkSpot can also be used without an internet connection. Users can still view, add, edit, and delete their parking records, and any changes made offline will be synchronized with the server once the connection is available again.


## 2. Domain Details

The main entity of the application is `ParkingSession`, which represents a parking location saved by the user.
Each parking session contains the following fields:

- **id** (UUID): A unique identifier for each parking record.
- **name** (String): A name chosen by the user, such as "University Parking" or "Shopping Mall".
- **address** (String): The address or a short description of where the car is parked.
- **latitude** (Double): The latitude of the parking location, which can be obtained using GPS.
- **longitude** (Double): The longitude of the parking location, which can be obtained using GPS.
- **parkingType** (String): The type of parking: free/paid.
- **startTime** (Date): The date and time when the car was parked.
- **endTime** (Date, optional): The date and time when the parking session ended, if the user chooses to record it.
- **notes** (String, optional): Additional information, such as the parking level or nearby landmarks.
Users can create and manage multiple parking sessions, allowing them to keep a history of their previous parking locations.



## 3. CRUD Operations
### Create – Add a Parking Session

Users can add a new parking session by entering a name, address, parking type, date, and optional notes (they can also use their phone's GPS to automatically save their current location)
After saving, the new parking session will appear in the list of saved parking records.

### Read – View Parking Sessions

Users can view all their saved parking sessions in a list, ordered from the most recent to the oldest.
Each item will display basic information, such as the parking name, address, and date. By selecting a parking session, users can see its full details and view the saved location on a map.

### Update – Edit a Parking Session

Users can edit an existing parking session if they want to correct or update its information.
For example, they can change the parking name, address, type, or notes. They can also update the saved GPS location if necessary.
The updated information will replace the previous details without creating a new parking record.

### Delete – Remove a Parking Session

Users can delete parking sessions they no longer want to keep in their history.
Before deleting a record, the application will display a confirmation message to prevent accidental deletion.
Once confirmed, the parking session will be removed from the list.


## 4. Data Persistence

ParkSpot will store parking sessions both locally on the user's device and on a remote server.
The local database will allow users to access their parking history even when they do not have an internet connection. The server will store the same parking records and keep them synchronized with the local database.
The following operations will be persisted both locally and on the server:

- **Create:** When a user adds a new parking session, it will be saved in the local database and sent to the server.
- **Read:** Parking sessions will be loaded from the local database, while the app will also check the server for updated information when an internet connection is available.
- **Update:** Changes made to an existing parking session will be saved locally and synchronized with the server.
- **Delete:** When a user deletes a parking session, it will be removed locally and the deletion will also be sent to the server.
If the device is offline, changes will be stored locally until the internet connection becomes available again.


## 5. Offline Behavior

ParkSpot will allow users to manage their parking sessions even when their device is not connected to the internet.

### Create – Adding a Parking Session Offline

Users can add a new parking session without an internet connection. The parking information will be saved in the local database and immediately displayed in the parking history.
Once the internet connection is restored, the new parking session will be sent to the server.

### Read – Viewing Parking Sessions Offline

Users can view their previously saved parking sessions without an internet connection.
The application will load the available records from the local database and display a message indicating that the device is offline. Any new changes from the server will be retrieved when the connection becomes available again.

### Update – Editing a Parking Session Offline

Users can edit an existing parking session while offline. The updated information will be saved locally, so the changes will remain available even if the application is closed and reopened.
When the internet connection is restored, the updated parking session will be synchronized with the server.

### Delete – Deleting a Parking Session Offline

Users can delete a parking session even without an internet connection. The record will disappear from the parking history, and the application will remember that it needs to be deleted from the server.
Once the device reconnects to the internet, the deletion will be synchronized with the server.

### Synchronization

The application will keep track of changes made while offline and synchronize them when an internet connection becomes available.
If synchronization fails, the changes will remain saved locally and the application will try again later. This ensures that users do not lose their parking information when the connection is interrupted.
The app will also check for updates from the server when the connection is restored.

## 6. App Mockups

The following mockups show the planned interface of ParkSpot.

### Parking History Screen

This is the main screen of the application, where users can view their saved parking sessions and access their details. Users can also add a new parking session using the "+" button.

![Parking History Screen](mockups/parking-history.png)

### Add / Edit Parking Screen

This screen allows users to add a new parking session or edit an existing one. Users can enter the parking details manually or use their current GPS location.

![Add or Edit Parking Screen](mockups/add-edit-parking.png)
