# UniHub Kiosk - Developer Guide



## 1\. Project Overview



UniHub Kiosk is a Windows desktop application

developed using Flutter.



The application is part of the UniHub graduation project.



The Kiosk Frontend is developed independently

from the Backend.



Until the Backend is ready, developers should

use mock data for testing and development.





## 2\. Project Structure



The project is organized into the following folders:



* app: Application setup and navigation.
* core: Shared application logic and configurations.
* features: Individual Kiosk features and screens.
* shared: Reusable widgets and utilities.
* test: Automated application tests.



Each developer must keep feature-specific

code inside the assigned feature folder.





## 3\. Feature Responsibilities



Each feature has its own folder inside lib/features/.



* idle: Idle Mode and Digital Notice Board.
* authentication: Student Authentication.
* home: Main Kiosk Menu.
* printing: PDF Printing Workflow.
* documents: Official Documents.
* assistant: UniMind AI and Campus Map.
* feedback: Feedback and Session End.



Each developer is responsible for implementing

the assigned feature.



Do not modify another developer's feature

without coordination with the team.





## 4\. Theme and Shared Widgets



The application uses a centralized theme

to maintain a consistent design.



Theme files:

* app\_colors.dart
* app\_theme.dart
* app_typography.dart



Use AppColors for shared colors.

Use Theme.of(context) for text styles and theme settings.



Available shared widgets:



* AppButton: Reusable button with loading support.
* AppTextField: Reusable input field with validation.
* AppLoadingIndicator: Loading indicator.
* AppErrorView: Error message with optional retry button.
* AppCard: Reusable card component.
* AppAppBar: Reusable application app bar.


### Shared Widgets Usage Examples

Import the shared widgets:

```dart
import 'package:material_ui/material_ui.dart';
import 'package:unihub_kiosk/shared/widgets/app_app_bar.dart';
import 'package:unihub_kiosk/shared/widgets/app_card.dart';
```

#### 1. Using AppAppBar

Use AppAppBar as the Scaffold appBar:

```dart
Scaffold(
  appBar: const AppAppBar(
    title: 'Main Kiosk Menu',
    centerTitle: true,
  ),
  body: const Center(
    child: Text('Welcome to UniHub Kiosk'),
  ),
);
```

Available properties:

* title: Required screen title.
* leading: Optional leading widget.
* actions: Optional list of action widgets.
* centerTitle: Controls title alignment.
* automaticallyImplyLeading: Controls automatic leading behavior.

#### 2. Using AppCard

Use AppCard to display content inside a reusable card:

```dart
AppCard(
  padding: const EdgeInsets.all(16),
  child: const Text('Student Information'),
);
```

Available properties:

* child: Required card content.
* onTap: Optional tap callback.
* padding: Internal card spacing.
* margin: External card spacing.
* elevation: Card shadow elevation.

Cards should follow the centralized application theme.

All shared widgets are located in:



lib/shared/widgets/



Developers should reuse these components

instead of creating duplicate versions.





## 5\. Application Navigation



The application uses a centralized navigation system.



Navigation files are located in:



lib/app/navigation/



Main files:



* app\_routes.dart: Defines all application route names.
* app\_router.dart: Maps routes to their screens.
* app\_navigation.dart: Provides navigation methods.



Available routes:



* / : Idle Mode.
* /authentication : Student Authentication.
* /home : Main Kiosk Menu.
* /printing : PDF Printing.
* /documents : Official Documents.
* /assistant : UniMind AI and Campus Map.
* /feedback : Feedback and Session End.



Use AppNavigation to move between screens.



Example:



AppNavigation.push(

context,

AppRoutes.authentication,

);



Use AppNavigation.back(context) to return

to the previous screen.
Use AppNavigation.replace(context, routeName) to replace
the current screen with another screen.

Use AppNavigation.resetToIdle(context) to clear the
navigation stack and return to the Idle screen.

Important:
resetToIdle() only changes navigation.
It does not end the student's session.
Use SessionManager.endSession() separately when needed.


Note: The current router uses temporary placeholder

screens until the actual feature screens are implemented.





## 6\. Session Management



The application uses a centralized SessionManager

to manage the current student session.



Session files:



* student\_session.dart: Stores student session data.
* session\_manager.dart: Starts and ends student sessions.
* session_scope.dart: Provides shared access to SessionManager across screens.



A StudentSession contains:



* studentId
* displayName
* startedAt



Available operations:



* startSession(): Starts a new student session.
* endSession(): Ends the current session.
* currentSession: Returns the current student session.
* hasActiveSession: Checks whether a session is active.



Important:

Session data is currently stored in memory only.



The same SessionManager instance should be shared

with the features that need access to the student session.

### Accessing the Student Session

Use SessionScope to access the shared SessionManager
from any screen inside the application.

Import:

```dart
import 'package:unihub_kiosk/core/session/session_scope.dart';
```

Inside a widget's build() method:

```dart

final sessionManager = SessionScope.of(context);

final currentSession = sessionManager.currentSession;

final hasActiveSession = sessionManager.hasActiveSession;


```


Widgets that access SessionScope.of(context) inside build()
automatically rebuild when the session changes.

Use SessionScope.maybeOf(context) when the scope
may not be available.



## 7\. Backend Integration and Network Layer



The Kiosk Frontend is developed independently

from the Backend.



The Backend is still under development.



Until the Backend API contract is finalized,

developers must use mock data for testing.



Network files:



* app\_config.dart: Stores API configuration.
* api\_client.dart: Handles HTTP requests.
* api\_exception.dart: Handles API errors.



The API Client currently supports:



* GET requests.
* POST requests.
* Custom request headers.
* JSON request and response handling.
* Request timeouts.
* Centralized API exceptions.

### Response Handling and Errors

The ApiClient handles different response types:

* JSON responses are decoded automatically.
* Empty responses return null.
* Plain text responses are returned as strings.
* HTTP errors are reported using ApiException.

Network errors and request timeouts are also
reported using ApiException.

If API_BASE_URL is missing or invalid,
the ApiClient throws a StateError before sending the request.

ApiException provides:

* message: Error description.
* statusCode: HTTP status code when available.
* responseBody: Server response details when available.

The Backend URL can be configured using:



flutter run -d windows --dart-define=API\_BASE\_URL=YOUR\_SERVER\_URL



Important Rules:



* Do not invent API endpoints.
* Do not assume request or response formats.
* Coordinate with the Backend team before integration.
* Keep API logic separate from UI code.
* Use mock data until real APIs are available.
* Do not treat simulated operations as real transactions.





## 8\. Testing and Code Quality



Before submitting any feature, developers must run:



Format the code:



dart format lib test



Check for code issues:



flutter analyze



Run automated tests:



flutter test



All tests must pass before submitting a Pull Request.



## 9\. Git Workflow



All developers must follow the shared Git workflow.



Rules:



* Do not work directly on the main branch.
* Create a separate branch for each feature.
* Keep commits focused and clear.
* Push changes to the remote repository.
* Open a Pull Request for review.
* Coordinate changes to shared files.
* Do not overwrite another developer's work.
* Never commit passwords, API keys, or secrets.



## 10\. Current Foundation Status



The initial Kiosk Foundation includes:



* Flutter Windows project setup.
* Centralized application theme.
* Application navigation and routes.
* Student session management.
* API configuration and HTTP client.
* Centralized API error handling.
* Reusable shared widgets.
* Automated tests.



Feature folders are ready for the assigned

team members to start implementation.

The feature folders currently contain placeholders only.
They provide the agreed project structure, not completed
screens or business functionality.

Assigned developers are responsible for implementing
and testing their own features.

The shared Kiosk Foundation is provided for reuse,
including theme, shared widgets, navigation,
session management, and the API client.

Backend integration must wait until the Backend API
contract is finalized and approved by the team.

The Backend integration will be completed

when the Backend API contract is finalized.

