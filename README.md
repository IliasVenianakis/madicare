

https://github.com/user-attachments/assets/5993be05-af8a-4f2c-871c-61ecbdfe3d1c



https://github.com/user-attachments/assets/60a381b3-c9c6-4d59-a884-1dca388aba16

# Medicare

## Environment & Build Requirements

| Component | Version / Configuration |
| :--- | :--- |
| **Flutter / Dart** | `3.35.0` (Dart `3.9`) — *Do not use 3.50 (requires Gradle 9.3.1+)* |
| **Java (JDK)** | `17` (Zulu), configured via `flutter config --jdk-dir` |
| **Gradle / AGP / Kotlin** | `8.12` / `8.9.1` / `2.1.0` (pre-configured in project) |
| **Android SDK** | `36` + Command-line Tools + accepted licenses |
| **NDK** | `27.0.12077973` *(downloaded automatically on first build)* |
| **Target Device** | Android 13+ (API 33+) — *Tested on API 37 emulator* |

---

## Project Description

This Android/Flutter application is built for monitoring and recording therapeutic regimens for patients with chronic diseases. The development emphasized usability, accessibility, and flexibility across different devices. The app supports both offline and online use, allowing patients to continue interacting with their data regardless of connectivity. Notifications are used to keep the user consistently informed about treatment events and updates.

### Key Features

* Recording and monitoring therapeutic regimens
* Editing user and doctor profile information
* Viewing and managing doctor details
* Closing or scheduling medical appointments
* Integration with a doctor’s online API service
* Dynamic layout to support a wide range of Android devices
* Local JSON storage combined with Firebase for online synchronization
* Restoring data from the online API when installing the app on a new device, syncing it back to local storage

### Architectural Notes

* **Initial Approach:** The application began with a rudimentary **MVC-style structure** to establish clear boundaries between the presentation layer and business logic.
* **State Management Evolution:** Early data flow between screens was handled using basic service classes and **getter/setter methods**. This approach was instrumental in understanding how state is passed and managed in a multi-screen app, but its limitations became clear as the application grew in complexity.
* **Refactoring Path:** The project provides an excellent foundation for a refactor using a dedicated state management pattern like **BLoC** or **Riverpod**, which would simplify complex data streams and enhance overall code clarity and testability.

Overall, this was my first large, full-featured application. While it has several architectural flaws, it served as an important learning experience in structuring a multi-screen application, handling mixed local/online data, and building complex user workflows in Flutter.

---

## Application Flow and Demonstrations

To provide a clear understanding of the application's structure and core user experiences, the following sections include the User Flow Diagram (UFD) and detailed demonstration videos of the most critical workflows.

### User Flow Diagram (UFD)

This comprehensive diagram visually maps the entire user journey, covering initial authentication, complex navigation pathways, and the critical data synchronization logic between the client's Local Database and Firebase:
* **Blue arrows:** Firebase operations
* **Green arrows:** Local database operations
* **Red arrows:** Operations involving either or both

<img width="1430" height="983" alt="ufd" src="https://github.com/user-attachments/assets/941707f4-8fd7-44be-8c51-23d19fdd2df8" />

---

## Core Feature Demonstrations

The following videos showcase the implementation and flexibility of the app's two primary feature sets.

### 1. Regimen and Medicine Creation Workflow

This demonstration focuses on the complex workflow for setting up a new medication and its associated notification schedule, highlighting the level of detail the application supports:

* **Medicine Details:** Defining the medicine's name, type, and total quantity.
* **Flexible Scheduling:** Configuration of the notification schema, including specific days of the week, recurrent frequency (e.g., every X days or 3 times a week), and precise hours for intake.
* **Ancillary Details:** Setting up advanced information such as comments, refill reminders, intake context (e.g., after food), and the overall treatment duration.

https://github.com/user-attachments/assets/5993be05-af8a-4f2c-871c-61ecbdfe3d1c


### 2. Doctor and Appointment Management

This video illustrates the functionality for managing healthcare providers and scheduling appointments:

* **Doctor Profile:** Creation of a new doctor profile, capturing information such as name, profession, and location.
* **Appointment Notification:** The process of setting and scheduling a notification for a medical appointment.

https://github.com/user-attachments/assets/60a381b3-c9c6-4d59-a884-1dca388aba16
