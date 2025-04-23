# Dokumentacja klas i metod projektu Tasker AI

## README.md

### Models (lib/models/)

- **Calendar** (lib/models/calendar.dart) – Reprezentuje kalendarz użytkownika z przypisanymi wydarzeniami. Przechowuje m.in. identyfikator, ID właściciela, strefę czasową, aktualnie wybrany rok i miesiąc, listę wydarzeń (obiekty `CalendarEvent`) oraz listy ID użytkowników z uprawnieniami odczytu i zapisu.
    - **Calendar.fromJson** (lib/models/calendar.dart) – Konstruktor fabryczny do tworzenia obiektu `Calendar` z podanej mapy danych (JSON).
    - **Calendar.toJson** (lib/models/calendar.dart) – Konwertuje obiekt `Calendar` na mapę danych (JSON).
    - **Calendar.copyWith** (lib/models/calendar.dart) – Tworzy kopię obiektu `Calendar`, pozwalając zmienić wybrane pola (pozostałe wartości są skopiowane z oryginału).
- **CalendarEvent** (lib/models/calendar_event.dart) – Reprezentuje wydarzenie kalendarza (np. spotkanie) z określonym tytułem, opisem, lokalizacją, czasem rozpoczęcia i zakończenia oraz atrybutami takimi jak całodniowość, powtarzalność i przypomnienia. Zawiera także listy ID zaproszonych i uczestniczących użytkowników oraz listę powiązanych identyfikatorów zadań.
    - **CalendarEvent.fromJson** (lib/models/calendar_event.dart) – Konstruktor fabryczny do tworzenia obiektu `CalendarEvent` z mapy (JSON).
    - **CalendarEvent.toJson** (lib/models/calendar_event.dart) – Konwertuje obiekt `CalendarEvent` na format mapy (JSON).
    - **CalendarEvent.copyWith** (lib/models/calendar_event.dart) – Tworzy kopię obiektu `CalendarEvent` z opcjonalnie zmienionymi wybranymi wartościami pól.
- **ProjectRoom** (lib/models/project_room.dart) – Reprezentuje pokój projektu z przypisanymi użytkownikami. Przechowuje m.in. tytuł, opis, listę zadań, ID administratora, listy zaproszonych i dołączonych użytkowników oraz flagę oznaczającą, czy projekt jest szablonem.
    - **ProjectRoom.fromJson** (lib/models/project_room.dart) – Konstruktor fabryczny do tworzenia obiektu `ProjectRoom` z mapy (JSON).
    - **ProjectRoom.toJson** (lib/models/project_room.dart) – Konwertuje obiekt `ProjectRoom` na format JSON (mapę danych).
    - **ProjectRoom.copyWith** (lib/models/project_room.dart) – Tworzy kopię obiektu `ProjectRoom`, umożliwiając nadpisanie wybranych pól.
- **CustomRecurrence** (lib/models/recurrence.dart) – Klasa określająca niestandardowe ustawienia powtarzalności wydarzenia lub zadania (gdy wybrano tryb `custom`). Pozwala zdefiniować co ile jednostek czasu (np. co X dni lub tygodni) zdarzenie ma się powtarzać oraz warunek zakończenia powtarzalności (po określonej liczbie powtórzeń lub do wskazanej daty).
    - **CustomRecurrence.fromJson** (lib/models/recurrence.dart) – Konstruktor fabryczny do tworzenia obiektu `CustomRecurrence` z mapy (JSON).
    - **CustomRecurrence.toJson** (lib/models/recurrence.dart) – Konwertuje obiekt `CustomRecurrence` na reprezentację JSON (mapę danych).
    - **CustomRecurrence.copyWith** (lib/models/recurrence.dart) – Tworzy kopię obiektu `CustomRecurrence` ze zmodyfikowanymi wybranymi wartościami pól.
- **RemainderSettings** (lib/models/remainder_settings.dart) – Reprezentuje konfigurację przypomnienia (notyfikacji) przed wydarzeniem lub zadaniem. Zawiera jedynie wartość określającą, ile minut przed czasem wydarzenia powinno pojawić się przypomnienie.
    - **RemainderSettings.fromJson** (lib/models/remainder_settings.dart) – Konstruktor fabryczny do tworzenia obiektu `RemainderSettings` z mapy (JSON).
    - **RemainderSettings.toJson** (lib/models/remainder_settings.dart) – Konwertuje obiekt `RemainderSettings` na format JSON.
    - **RemainderSettings.copyWith** (lib/models/remainder_settings.dart) – Tworzy kopię obiektu `RemainderSettings` z opcjonalnie zmienionym czasem przypomnienia (minuty przed wydarzeniem).
- **Task** (lib/models/task.dart) – Reprezentuje pojedyncze zadanie do wykonania wraz z jego szczegółami. Przechowuje m.in. tytuł, opis, status ukończenia, przypisane kategorie (lista), pozycję w kategorii, priorytet, tagi, datę rozpoczęcia i zakończenia, a także ustawienia powtarzania zadania (typ powtarzalności i ewentualne niestandardowe ustawienia) oraz listę przypomnień.
    - **Task.fromJson** (lib/models/task.dart) – Konstruktor fabryczny do tworzenia obiektu `Task` z mapy (JSON).
    - **Task.toJson** (lib/models/task.dart) – Konwertuje obiekt `Task` na format JSON.
    - **Task.copyWith** (lib/models/task.dart) – Tworzy kopię obiektu `Task` z możliwością podmiany wybranych pól.
- **User** (lib/models/user.dart) – Model użytkownika aplikacji. Przechowuje m.in. unikalne ID, adres email, nazwę, URL zdjęcia profilowego, listę ID powiązanych kalendarzy, datę utworzenia konta, czas ostatniej aktywności oraz flagę oznaczającą, czy użytkownik jest aktywny.
    - **User.fromJson** (lib/models/user.dart) – Konstruktor fabryczny do tworzenia obiektu `User` z mapy (JSON).
    - **User.toJson** (lib/models/user.dart) – Konwertuje obiekt `User` na format JSON.
    - **User.copyWith** (lib/models/user.dart) – Tworzy kopię obiektu `User` ze zmienionymi podanymi polami (pozostałe dane pozostają bez zmian).
- **AppDatabase** (lib/models/database.dart) – Klasa lokalnej bazy danych (Drift) zawierająca definicje tabel (m.in. Users, Calendars, Tasks itp.) i konfigurację połączenia. Rozszerza wygenerowaną klasę `_\$AppDatabase` i służy jako główny punkt dostępu do bazy danych aplikacji.

### Repositories (lib/repositories/)

### Interfejsy

- **CalendarRepository** (lib/repositories/interfaces/calendar_repository.dart) – Interfejs repozytorium kalendarzy definiujący metody tworzenia, odczytu, aktualizacji i usuwania obiektów `Calendar`. Zawiera również operacje zarządzania uprawnieniami dostępu (dodawanie/usuwanie użytkowników z prawami odczytu lub zapisu oraz sprawdzanie tych uprawnień).
- **CalendarEventRepository** (lib/repositories/interfaces/calendar_event_repository.dart) – Interfejs repozytorium wydarzeń kalendarza. Umożliwia tworzenie, pobieranie (po ID, według kalendarza lub zakresu dat), aktualizację i usuwanie obiektów `CalendarEvent`, a także zarządzanie powiązaniami zadań z wydarzeniem oraz obsługę zaproszeń (zapraszanie użytkowników, akceptowanie/odrzucanie zaproszeń i pobieranie list zaproszonych oraz uczestników wydarzenia).
- **ProjectRoomRepository** (lib/repositories/interfaces/project_room_repository.dart) – Interfejs repozytorium pokojów projektowych. Definiuje metody tworzenia, pobierania (w tym listy projektów danego użytkownika), aktualizacji i usuwania obiektów `ProjectRoom`, zarządzania uczestnikami projektu (zapraszanie użytkowników, akceptowanie zaproszeń, zmiana ról, usuwanie z projektu, pobieranie list zaproszonych i dołączonych użytkowników) oraz powiązaniami zadań (dodawanie/usuwanie zadania z projektu i pobieranie listy ID zadań przypisanych do projektu).
- **TaskRepository** (lib/repositories/interfaces/task_repository.dart) – Interfejs repozytorium zadań. Oferuje metody tworzenia, pobierania (w tym filtrowania zadań po użytkowniku, projekcie, zakresie dat, kategorii, priorytecie), aktualizacji (m.in. oznaczanie ukończenia zadania, zmianę priorytetu, kategorii, pozycji) i usuwania obiektów `Task`. Dodatkowo zapewnia funkcje zarządzania tagami zadań (dodawanie, usuwanie tagu oraz pobieranie listy tagów powiązanych z zadaniem).
- **UserRepository** (lib/repositories/interfaces/user_repository.dart) – Interfejs repozytorium użytkowników. Zawiera metody tworzenia nowego obiektu `User`, pobierania użytkowników (po ID lub email), aktualizacji danych użytkownika i jego usunięcia. Ponadto definiuje funkcje do aktualizacji statusu aktywności (ustawianie daty ostatniej aktywności, oznaczanie jako aktywny) oraz zarządzania listą ID kalendarzy powiązanych z użytkownikiem (dodawanie/usuwanie powiązania kalendarza i pobieranie listy kalendarzy użytkownika).

### Implementacje (Drift)

- **DriftCalendarRepository** (lib/repositories/implementations/drift/drift_calendar_repository.dart) – Implementacja `CalendarRepository` wykorzystująca lokalną bazę danych Drift (`AppDatabase`). Umożliwia wykonywanie operacji na kalendarzach (CRUD oraz zarządzanie uprawnieniami dostępu) poprzez zapisywanie i odczyt danych z lokalnej bazy.
- **DriftCalendarEventRepository** (lib/repositories/implementations/drift/drift_calendar_event_repository.dart) – Implementacja `CalendarEventRepository` z użyciem bazy Drift. Realizuje operacje na obiektach `CalendarEvent` (dodawanie, pobieranie, modyfikację i usuwanie wydarzeń) oraz obsługę powiązanych zadań i zaproszeń, przechowując dane w lokalnej bazie.
- **DriftProjectRoomRepository** (lib/repositories/implementations/drift/drift_project_room_repository.dart) – Implementacja `ProjectRoomRepository` oparta na Drift. Zapewnia zarządzanie danymi pokojów projektowych (CRUD, obsługa uczestników, powiązane zadania) w lokalnej bazie danych aplikacji.
- **DriftTaskRepository** (lib/repositories/implementations/drift/drift_task_repository.dart) – Implementacja `TaskRepository` z użyciem Drift. Odpowiada za lokalne przechowywanie i obsługę zadań (wraz z ich atrybutami jak kategorie, priorytet, tagi) w bazie danych urządzenia.
- **DriftUserRepository** (lib/repositories/implementations/drift/drift_user_repository.dart) – Implementacja `UserRepository` wykorzystująca bazę Drift. Zapewnia lokalne przechowywanie i modyfikację danych użytkowników oraz ich powiązań z kalendarzami i statusami aktywności.

### Services (lib/services/)

- **AppwriteService** (lib/services/appwrite_service.dart) – Serwis narzędziowy do konfiguracji i uzyskiwania instancji usług Appwrite. Udostępnia statyczne metody do pobierania skonfigurowanego klienta Appwrite (`Client`) oraz obiektów API: bazy danych (`Databases`), kont użytkowników (`Account`) i przechowywania plików (`Storage`).
    - **AppwriteService.getClient** (lib/services/appwrite_service.dart) – Zwraca skonfigurowany obiekt `Client` dla Appwrite (ustawia endpoint, ID projektu itp.).
    - **AppwriteService.getDatabases** (lib/services/appwrite_service.dart) – Zwraca instancję `Databases` (dostęp do bazy danych Appwrite) korzystając z domyślnego klienta.
    - **AppwriteService.getAccount** (lib/services/appwrite_service.dart) – Zwraca instancję `Account` (obsługa kont użytkowników w Appwrite) korzystając z domyślnego klienta.
    - **AppwriteService.getStorage** (lib/services/appwrite_service.dart) – Zwraca instancję `Storage`, umożliwiającą zarządzanie plikami w Appwrite (również wykorzystuje domyślnego klienta).
- **AuthService** (lib/services/auth_service.dart) – Serwis do obsługi uwierzytelniania użytkowników (integracja z Appwrite). Oferuje funkcje rejestracji nowych kont, logowania użytkownika, wylogowania oraz pobierania bieżącego zalogowanego użytkownika (również poprzez Riverpod).
    - **AuthService.getCurrentUser** (lib/services/auth_service.dart) – Pobiera aktualnie zalogowanego użytkownika z Appwrite (lub zwraca `null`, jeśli nikt nie jest zalogowany).
    - **AuthService.login** (lib/services/auth_service.dart) – Loguje użytkownika przy użyciu adresu email i hasła, wykorzystując API Appwrite.
    - **AuthService.register** (lib/services/auth_service.dart) – Rejestruje nowego użytkownika o podanej nazwie, adresie email i haśle w usłudze Appwrite.
    - **AuthService.logout** (lib/services/auth_service.dart) – Wylogowuje bieżącego użytkownika (zamyka jego sesję w Appwrite).
    - **AuthService.currentUser** (lib/services/auth_service.dart) – Zwraca aktualnego użytkownika z wykorzystaniem dostarczonego `Ref` (Riverpod) – do użycia np. w providerze stanu uwierzytelnienia.
- **CalendarService** (lib/services/calendar_service.dart) – Serwis do zarządzania kalendarzami i wydarzeniami poprzez API Appwrite. Umożliwia m.in. pobranie listy kalendarzy danego użytkownika z bazy Appwrite, utworzenie nowego kalendarza oraz dodawanie, aktualizowanie i usuwanie wydarzeń w kalendarzu.
    - **CalendarService.getUserCalendars** (lib/services/calendar_service.dart) – Pobiera z bazy Appwrite wszystkie kalendarze, do których dany użytkownik ma dostęp (jako właściciel lub uczestnik).
    - **CalendarService.createCalendar** (lib/services/calendar_service.dart) – Tworzy nowy dokument kalendarza w bazie danych Appwrite na podstawie obiektu `Calendar`.
    - **CalendarService.addEvent** (lib/services/calendar_service.dart) – Dodaje nowe wydarzenie kalendarzowe do bazy danych Appwrite.
    - **CalendarService.updateEvent** (lib/services/calendar_service.dart) – Zapisuje zmiany istniejącego wydarzenia w bazie Appwrite.
    - **CalendarService.deleteEvent** (lib/services/calendar_service.dart) – Usuwa wskazane wydarzenie z bazy danych Appwrite.
