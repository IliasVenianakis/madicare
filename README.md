<h2>Project Description</h2>

This Android/Flutter application is built for monitoring and recording therapeutic regimens for patients with chronic diseases. The development emphasized usability, accessibility, and flexibility across different devices. The app supports both offline and online use, allowing patients to continue interacting with their data regardless of connectivity. Notifications are used to keep the user consistently informed about treatment events and updates.

<h3>Key features include:</h3>

  * Recording and monitoring therapeutic regimens

  * Editing user and doctor profile information

  * Viewing and managing doctor details

  * Closing or scheduling medical appointments

  * Integration with a doctor’s online API service

  * Dynamic layout to support a wide range of Android devices

  * Local JSON storage combined with Firebase for online synchronization

  * Restoring data from the online API when installing the app on a new device, syncing it back to local storage

<h3> Architectural Notes: </h3>

* **Initial Approach:** The application began with a rudimentary **MVC-style structure** to establish clear boundaries between the presentation layer and business logic.
* **State Management Evolution:** Early data flow between screens was handled using basic service classes and **getter/setter methods**. This approach was instrumental in understanding how state is passed and managed in a multi-screen app, but its limitations became clear as the application grew in complexity.
* **Refactoring Path:** The project provides an excellent foundation for a refactor using a dedicated state management pattern like **BLoC** or **Riverpod**, which would simplify complex data streams and enhance overall code clarity and testability.


Overall, this was my first large, full-featured application. While it has several architectural flaws, it served as an important learning experience in structuring a multi-screen application, handling mixed local/online data, and building complex user workflows in Flutter.

<h3>Application Flow and Demonstrations</h3>

 To provide a clear understanding of the application's structure and core user experiences, the following sections include the User Flow Diagram (UFD) and detailed demonstration videos of the most critical workflows.

<h3>User Flow Diagram (UFD)</h3>

 This comprehensive diagram visually maps the entire user journey, covering initial authentication, complex navigation pathways, and the critical data synchronization logic between the client's Local Database and Firebase.
 Blue arrows are firebase .
 Green arrows are local database.
 Red arrows are when it can be both or they are both.

<img width="1430" height="983" alt="ufd" src="https://github.com/user-attachments/assets/941707f4-8fd7-44be-8c51-23d19fdd2df8" />

<h3>Core Feature Demonstrations</h3>

The following videos showcase the implementation and flexibility of the app's two primary feature sets.

<h3>1. Regimen and Medicine Creation Workflow</h3>

This demonstration focuses on the complex workflow for setting up a new medication and its associated notification schedule, highlighting the level of detail the application supports:

   * Medicine Details: Defining the medicine's name, type, and total quantity.

   * Flexible Scheduling: Configuration of the notification schema, including specific days of the week, recurrent frequency (e.g., every X days or 3 times a week), and precise hours for intake.

   * Ancillary Details: Setting up advanced information such as comments, refill reminders, intake context (e.g., after food), and the overall treatment duration.

https://github.com/user-attachments/assets/e7f27032-d90d-484b-b936-8125fef03e38

<h3>2. Doctor and Appointment Management</h3>

This video illustrates the functionality for managing healthcare providers and scheduling appointments:

  * Doctor Profile: Creation of a new doctor profile, capturing information such as name, profession, and location.

  * Appointment Notification: The process of setting and scheduling a notification for a medical appointment.



<p align="center">https://github.com/user-attachments/assets/9b284788-fb02-4182-b971-5217c3713b67</p>


