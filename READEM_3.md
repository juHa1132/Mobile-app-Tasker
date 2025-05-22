# Tasker AI – Dokumentacja techniczna

## Przegląd aplikacji

**Tasker AI** to aplikacja mobilna napisana we Flutterze, służąca do zarządzania zadaniami (taskami) i projektami („Project Room”). Posiada ekrany do tworzenia, edycji i usuwania zadań, a także obsługę projektów (tablic) z własnymi listami zadań. Poniżej opisujemy główne klasy i funkcje z folderu `lib/views` oraz powiązanych modeli i providerów.

## Ekrany i klasy związane z taskami

### `AddScreen` – dodawanie nowego zadania

- **Lokalizacja**: `lib/views/add/add_screen.dart`.
- Klasa `AddScreen` dziedziczy po `ConsumerStatefulWidget`, co umożliwia dostęp do stanów i providerów Riverpod. Przyjmuje opcjonalnie parametr `ProjectRoom? projectRoom` – jeśli nie jest `null`, zadanie będzie dodawane do określonego projektu.
- **Formularz**: Zawiera pola na tytuł (`_titleController`), opis (`_descriptionController`), daty i czasy rozpoczęcia (`selectedDateStart`, `startTime`) i zakończenia (`selectedDateEnd`, `endTime`), priorytet (`selectedPriority` z typu `TaskPriority`), tagi (`tags: List<String>`), przypomnienia (`reminders: List<RemainderSettings>`) oraz wybór pokoju projektu (`selectedProjectRoom`). Używa też kontrolerów tekstu do wprowadzania.
- **Metoda `_saveTask()`**: Kluczowa funkcja wywoływana przy zatwierdzeniu formularza. Działa następująco:
    1. Weryfikuje poprawność pól (np. czy tytuł nie jest pusty).
    2. Pobiera aktualnego użytkownika i w razie potrzeby tworzy go w bazie (repozytorium `userRepository`).
    3. Tworzy obiekt `Task` z wybranymi właściwościami:
        - `id`: nowy UUID.
        - `title`: z pola tekstowego.
        - `description`: tekst lub `null`.
        - `dateStart`, `dateEnd`: z wybranych dat i godzin.
        - `priority`: wybrany priorytet (`TaskPriority`).
        - `tag`: lista `tags`.
        - `remainderSettings`: lista `reminders`.
        - `projectId`: jeśli `AddScreen` dostał `projectRoom`, to jego `id`, w przeciwnym razie `selectedProjectRoom?.id` (możliwość przypisania do projektu).
        - `isCompleted`: domyślnie `false`.
        - Pola opcjonalne `category`, `positionInCategory` są hardkodowane (zwykle „General” i `0`).
    4. Wywołuje `taskRepository.createTask(task, currentUser.id)` – zapisuje zadanie do bazy danych.
    5. Odświeża interfejs: inkrementuje wersję zadań w `appStateProvider` (pozwala na ponowne wczytanie).
    6. Po udanym zapisie wraca do ekranu głównego (nawigacja `Navigator.pop()` i `context.go('/home')`).
- **Pola istotne**:
    - `_titleController`, `_descriptionController`: kontrolery pól tekstowych (tytuł, opis).
    - `selectedDateStart`, `selectedDateEnd`, `startTime`, `endTime`: daty i czasy zadania.
    - `selectedPriority`: priorytet zadania (`TaskPriority.low/medium/high`).
    - `tags`: lista tagów (`List<String>`).
    - `reminders`: lista obiektów `RemainderSettings`, określających np. ile minut przed terminem ma być przypomnienie.
    - `selectedProjectRoom`: referencja do wybranego projektu (jeśli tworzymy zadanie wewnątrz projektu).

### `EditTaskScreen` – edycja lub usuwanie zadania

- **Lokalizacja**: `lib/views/edit/edit_task.dart`.
- Klasa `EditTaskScreen` przyjmuje w konstruktorze `Task task` – zadanie do edycji. Inicjalizuje swoje pola z danych tego zadania w `initState`: m.in. ustawia `_titleController.text = task.title` i podobnie `description`, `selectedDateStart = task.dateStart`, `selectedPriority = task.priority` itd. Umożliwia więc edycję bieżących wartości.
- **Metoda `_saveTask()`**: Podobna do dodawania, ale:
    1. Tworzy nowy obiekt `Task` **z tym samym `id`** co istniejące (pole `id` przechowywane w stanie) a zaktualizowanymi polami formularza.
    2. Wywołuje `taskRepository.updateTask(task)` (zwracając do bazy zmiany).
    3. Odświeża stan aplikacji (`appStateProvider.incrementTasksVersion()`).
    4. Pokazuje informację (SnackBar), zamyka ekran (`Navigator.pop()`).
- **Metoda `deleteTask()`**: Pozwala usunąć zadanie:
    1. Pokazuje **AlertDialog** potwierdzenia (przyciski „Cancel” i „Delete”).
    2. Jeśli użytkownik potwierdzi, wywołuje `taskRepository.deleteTask(widget.task.id)`.
    3. Inkrementuje wersję zadań i unieważnia providery (`todayTasksProvider`, `allTasksProvider` etc.), by odświeżyć UI.
    4. Wyświetla informację („Task was deleted!”) i cofa do poprzedniego ekranu.
- **Pola istotne**:
    - Kontrolery `_titleController`, `_descriptionController` (z wypełnionymi początkowo danymi).
    - `id`: identyfikator zadania (przekazany przez konstruktor).
    - `selectedDateStart`, `selectedDateEnd`, `startTime`, `endTime`: nowe (lub zmienione) daty/czasy.
    - `selectedPriority`: wybrany nowy priorytet (początkowo ustawiony na istniejący).
    - `tags`, `reminders`: początkowo skopiowane z zadania, mogą być edytowane.
    - `isCompleted`: początkowo `widget.task.isCompleted`, można zmienić (istotne przy zapisie).

## Zadania i widok listy zadań

### `TasksScreen` – lista zadań i projektów

- **Lokalizacja**: `lib/views/task/tasks_screen.dart`.
- **Cel**: Pokazuje dwie zakładki – „Project Rooms” (lista projektów/boards) i „Tasks” (lista wszystkich zadań). Domyślnie wyświetla „Project Rooms”. Umożliwia wyszukiwanie i przechodzenie do szczegółów.
- **Zmienne stanu**:
    - `_selectedView`: string „Project Rooms” lub „Tasks” – decyduje, co wyświetlić.
    - `_allProjects`, `_projects`: listy typu `ProjectRoom` – wszystkie projekty oraz aktualnie filtrowane (np. po wyszukiwaniu).
    - `_allTasks`, `_tasks`: listy `Task` – wszystkie zadania i ich filtr.
- **Metoda `_loadData()`**: Pobiera dane z providerów:
    
    ```dart
    final projectsAsync = await ref.read(userProjectRoomsProvider.future);
    final tasksAsync = await ref.read(allTasksProvider.future);
    
    ```
    
    Potem ustawia `_allProjects = projectsAsync`, `_projects = _allProjects`; analogicznie dla `_allTasks` i `_tasks`.
    
- **Interfejs**:
    - Pole wyszukiwania (TextField) filtrujące `_projects` lub `_tasks` w zależności od trybu.
    - Przyciskami `GestureDetector` można zmieniać `_selectedView` (przełącznik „Project Rooms” / „Tasks”).
    - Jeśli `_selectedView == 'Tasks'`: pokazuje `ListView.builder` z zadaniami:
        - Każda pozycja to `ListTile` z Checkboxem (`value: task.isCompleted`), tytułem (skreslony jeżeli ukończone), opisem i godzinami (format `HH:mm`).
        - Kliknięcie listy otwiera `EditTaskScreen(task: task)`, po powrocie `_loadData()` odświeża dane.
        - Checkbox zmienia status ukończenia: wywołuje `taskRepository.markTaskAsCompleted(task.id, value)` i odświeża providery zadań (podobnie jak w `PartyTasksScreen`).
    - Jeśli `_selectedView == 'Project Rooms'`: pokazuje `GridView.builder` z kartami projektów.
        - Karta projektu (`_buildProjectCard`) zawiera tytuł, opis, pasek postępu (%) ukończenia (przez provider `projectCompletionProvider(project)`), liczbę zadań i procent ukończonych.
        - Kliknięcie karty otwiera `PartyTasksScreen(project: project, index: index)`. Następnie odświeża `_loadData()`.
- **Filtrowanie**: `searchItem(query)`: jeśli w widoku „Project Rooms”, filtruje `_allProjects` po zawartości tytułu; analogicznie dla „Tasks” po tytule zadania. Zmienia `_projects` lub `_tasks`.

## Ekrany powiązane z projektami

### `AddProjectRoom` – tworzenie nowego projektu

- **Lokalizacja**: `lib/views/add/add_project_room.dart`.
- **Formularz**: Pola: tytuł (`_titleController`), opis (`_descriptionController`), lista zaproszonych (`invitedUsers: List<String>` – tu testowo), flaga `isTemplate` (szablon).
- **Metoda `_saveProjectRoom()`**:
    1. Weryfikuje tytuł (nie może być pusty).
    2. Pobiera aktualnego użytkownika. Jeśli nie ma go w bazie, tworzy (`userRepository.createUser`).
    3. Tworzy obiekt `ProjectRoom` z:
        - `id`: nowy UUID.
        - `title`, `description`: z formularza (opis może być `null` jeśli pusty).
        - `tasks`: początkowo pusta lista (zadania dodawane później).
        - `adminId`: ID bieżącego użytkownika.
        - `invitedUsersId`: lista zawierająca admina i zaproszonych.
        - `acceptedInvitationUsersId`: admin automatycznie dodany jako zaakceptowany.
        - `isTemplate`: flaga z formularza.
    4. Zapisuje projekt do bazy: `projectRoomRepository.createProjectRoom(projectRoom)`.
    5. Inkrementuje wersję projektów (`appStateProvider.incrementProjectRoomsVersion()`).
    6. Zamyka ekran (`Navigator.pop()`).
- **Pola istotne**:
    - `_titleController`, `_descriptionController`: tekst pola tytułu i opisu.
    - `invitedUsers`: lista stringów (np. adresy e-mail). Testowo dodaje admina.
    - `isTemplate`: czy projekt jest szablonem.
    - `isLoading`: flaga przy zapisie.

### `PartyTasksScreen` – ekran pojedynczego projektu

- **Lokalizacja**: `lib/views/projectRoom/project_room.dart`.
- **Konstruktor**: Przyjmuje `ProjectRoom project` i `int index` (indeks w liście, używany do kolorowania karty).
- **Zmienne stanu**:
    - `_allTasks`: lista `Task` zadań z tego projektu.
    - `_tasks`: lista niewykonanych zadań.
    - `_completedTasks`: lista ukończonych zadań.
- **Metoda `_loadData()`**: Ładuje projekt z repozytorium: `projectRoomRepository.getProjectRoomById(widget.project.id)` (możliwe, że aktualizuje listę zadań). Następnie dzieli zadania: do `_tasks` wchodzi te, gdzie `!t.isCompleted`, a `_completedTasks` to reszta.
- **Edycja tytułu/opisu**: Używa komponentu `SimpleEditableTitle` z folderu `views/components/editable_tite.dart`. Po zmianie tytułu lub opisu wywołuje `projectRoomRepository.updateProjectRoom(updated)` i aktualizuje `widget.project = updated` oraz inkrementuje wersję projektów. Dzięki temu można edytować nazwę i opis pokoju bez dodatkowego ekranu.
- **Dodawanie zadania do projektu**: Przycisk „Add new Tasks” (pomarańczowa ikona plus) wywołuje `_addNewTask(context, widget.project)`, czyli `Navigator.push` do `AddScreen(projectRoom: project)`. Po powrocie ponownie ładuje dane. W efekcie nowe zadanie automatycznie dostaje `projectId` tego projektu.
- **Lista zadań**:
    - Działa podobnie jak w `TasksScreen`, ale tylko dla tego projektu.
    - Metoda `_buildTaskCard(Task task, bool isCompleted)`: generuje Card z Checkboxem (zmieniającym `isCompleted`), tytułem, itd. Kliknięcie w ListTile otwiera `EditTaskScreen(task: task)`.
    - Checkbox wywołuje `_toggleTask(task, value)`, który:
        - Wywołuje `taskRepository.markTaskAsCompleted(task.id, value)`.
        - Inkrementuje wersję zadań i unieważnia providery (jak w innych miejscach).
        - Ponownie ładuje dane (`_loadData()`) i ustawia state.
- **Usuwanie projektu**: Przycisk „Delete Project Room” (ikona kosza) wywołuje `_deleteProject()`:
    1. Pokazuje dialog potwierdzenia („Delete Project Room?”).
    2. Jeśli potwierdzone, wywołuje `projectRoomRepository.deleteProjectRoom(widget.project.id)`.
    3. Inkrementuje `appStateProvider.incrementProjectRoomsVersion()`.
    4. Informuje („Task was deleted!” – błąd w tekście) i wraca do poprzedniego ekranu.
- **Wygląd główny**: Ekran budowany w `build()`:
    - Strzałka w lewo (powrót).
    - Duży header z nazwą i opisem projektu (z gradientem tła).
    - Sekcja „ToDo”: lista `_tasks`.
    - Sekcja „Completed”: lista `_completedTasks`.
    - Przycisk „Add new Tasks” i „Delete Project Room” u dołu.

## Pozostałe ekrany i nawigacja

### `HomeScreen` – ekran główny

- **Lokalizacja**: `lib/views/home/home_screen.dart`.
- Pokazuje powitanie, cytat motywacyjny oraz:
    - **Przypięty projekt („Pinned board”)**: korzysta z providera `pinnedProjectRoomProvider`. Jeśli projekt jest przypięty, pokazuje jego kartę za pomocą `_buildProjectCard(ref, project, 0, isPinned: true)`. Jeśli brak – informuje, żeby utworzyć pierwszy projekt.
    - **Zadania na dziś**: lista zadań z providera `todayTasksProvider` (zadania, których `dateStart` to dzisiaj lub podobnie). Pokazuje tytuły, checkbox, godziny – analogicznie do `TasksScreen`. Checkbox działa jak wcześniej (zmiana statusu, odświeżenie).
    - **Statystyka zadań**: `todayTasksStatsProvider` pokazuje ile zadań zostało ukończonych z wszystkich (np. „2/5 completed”).
    - **Lista projektów**: poniżej jest nagłówek „Your Projects” i pozioma `ListView` kart projektów (pobiera `userProjectRoomsProvider`). Tylko podobne do widoku w `TasksScreen` (karty z nazwami, opisami, paskami postępu). Możliwość kliknięcia, choć kod widoczny się urywa – zapewne także otwiera `PartyTasksScreen`.

### `MainNavigationScreen` – główna nawigacja

- **Lokalizacja**: `lib/views/home/main_navigation_screen.dart`.
- Zarządza dolnym paskiem nawigacyjnym i wyborem ekranu:
    - Provider `selectedTabProvider` (int) przechowuje aktywną zakładkę.
    - W `build()`: lista `screens = [HomeScreen(), TasksScreen(), CalendarScreen()]`.
    - Wyświetla wybrany ekran (`screens[selectedTab]`), a pod spodem pasek (kolorowy tab bar) z czterema ikonami: Home, Task, Calendar, Add.
    - Tapnięcie w ikonę:
        - Jeśli to przycisk „add” (index 3), otwiera dialog (`showDialog`) z wyborem: „Add new Task” lub „Add new Project Room”.
            - „Add new Task”: zamyka dialog i `Navigator.push` do `AddScreen()` (bez `projectRoom`).
            - „Add new Project Room”: przenosi do `AddProjectRoom

## Diagramy

### Diagram podstawowych klas: Task i Project Room

![image.png](classes.png)

### Flowchart działania nawigacji w aplikacji

![image.png](flowchart.png)

### Raport z programowania zwinnego w Jira

![image.png](raport_z_jira.png)

![image.png](raport_z_jira_2.png)

### Pokrycie kodu testami

![image.png](pokrycie_kodu.png)
