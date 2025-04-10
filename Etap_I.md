# WAM zespół 5

Created: March 17, 2025 12:11 PM
Reviewed: No

# TaskerAI - Wieloplatformowa Aplikacja do Zarządzania Zadaniami

## 1. Przegląd Projektu

TaskerAI to innowacyjna aplikacja wieloplatformowa tworzona przy użyciu frameworka Flutter, która integruje funkcje kalendarza, listy zadań oraz inteligentnego asystenta do zarządzania czasem. Aplikacja wykorzystuje sztuczną inteligencję do optymalizacji harmonogramów użytkowników, proponowania terminów spotkań i dynamicznego dostosowywania się do zmian w planach.

## 2. Główne Funkcjonalności

### 2.1. Podstawowe Moduły

- **Kalendarz** - zaawansowany widok kalendarza z różnymi perspektywami (dzień, tydzień, miesiąc)
- **Lista zadań (Todo)** - zarządzanie zadaniami z priorytetyzacją i terminami
- **Whiteboard** (opcjonalnie) - przestrzeń do organizacji myśli i planowania projektów

### 2.2. Integracja Danych

- **Synchronizacja między modułami** - zmiany wprowadzone w kalendarzu automatycznie aktualizują listy zadań i odwrotnie
- **Integracja z natywnymi kalendarzami** - importowanie i eksportowanie wydarzeń z/do kalendarzy systemowych
- **Przechowywanie danych w chmurze** - synchronizacja danych między urządzeniami poprzez konta użytkowników

### 2.3. Funkcje AI

- **Inteligentne propozycje terminów** - analiza dostępności w kalendarzu i preferencji użytkownika
- **Sugestie zadań** - automatyczne propozycje czynności związanych z planowanymi wydarzeniami
- **Dynamiczna adaptacja** - proponowanie alternatywnych terminów w przypadku zmian w harmonogramie

## 3. Funkcje Społecznościowe

### 3.1. Współpraca Między Użytkownikami

- **Współdzielenie kalendarzy** - możliwość udostępniania wybranych wydarzeń innym użytkownikom
- **Wspólne planowanie wydarzeń** - koordynacja terminów spotkań z uwzględnieniem dostępności wszystkich uczestników
- **Współpraca przy projektach** - wspólne listy zadań i zarządzanie postępem prac

### 3.2. Szablony Wydarzeń

- **Gotowe presety** dla różnych typów aktywności:
    - Organizacja imprez
    - Planowanie zakupów
    - Spotkania biznesowe
    - Współpraca przy projektach
    - Inne szablony dostosowane do potrzeb użytkowników

## 4. Dodatkowe Funkcje

### 4.1. Habit Tracker

- **Śledzenie nawyków** - monitorowanie regularnych aktywności
- **Statystyki i raporty** - wizualizacja postępów w budowaniu nawyków
- **Przypomnienia** - inteligentne powiadomienia wspierające budowanie nawyków

### 4.2. Dostępność

- **Interfejs dostosowany do potrzeb osób z niepełnosprawnościami**
- **Wielojęzyczny interfejs**

## 5. Architektura Techniczna

### 5.1. Struktura Projektu

- **Modularna architektura** - pozwalająca na łatwe dodawanie nowych funkcjonalności
- **Cross-platformowa kompatybilność** - działanie na systemach iOS, Android
- **API-first design** - przygotowanie do integracji z zewnętrznymi usługami

### 5.2. Backend i Bezpieczeństwo

- **System zarządzania kontami użytkowników**
- **Bezpieczne przechowywanie danych w chmurze**
- **System kluczy API** - użytkownicy wprowadzają klucz API do LLM podczas tworzenia konta

## 6. Plan Rozwoju

### 6.1. Faza Pierwsza

- Implementacja podstawowych funkcji kalendarza i listy zadań
- Integracja z natywnymi kalendarzami
- System kont użytkowników

### 6.2. Faza Druga

- Dodanie funkcji AI
- Implementacja współdzielenia między użytkownikami
- Dodanie szablonów wydarzeń

### 6.3. Faza Trzecia

- Dodanie Habit Trackera
- Ulepszenia dostępności

---

# Analiza MoSCoW dla projektu TaskerAI

## Must Have (Musi być)

Te funkcjonalności są absolutnie niezbędne i bez nich aplikacja nie ma racji bytu:

1. **Podstawowy system kalendarza**
    - Widoki dzień/tydzień/miesiąc
    - Tworzenie, edycja i usuwanie wydarzeń
    - Powiadomienia i przypomnienia
2. **Podstawowa lista zadań (Todo)**
    - Dodawanie, edycja i usuwanie zadań
    - Ustawianie terminów wykonania
    - Oznaczanie zadań jako wykonane (z animacją)
3. **Integracja kalendarza z listą zadań**
    - Synchronizacja pomiędzy kalendarzem a listą zadań
    - Automatyczna aktualizacja w obu modułach po dokonaniu zmian
4. **System kont użytkowników**
    - Rejestracja i logowanie
    - Podstawowy profil użytkownika
5. **Podstawowe przechowywanie danych w chmurze**
    - Synchronizacja między urządzeniami
    - Automatyczne kopie zapasowe
6. **Interfejs dostosowany do różnych platform**
    - Funkcjonalność na iOS i Android
    - Responsywny design

## Should Have (Powinno być)

Te funkcjonalności są ważne, ale nie krytyczne dla pierwszej wersji:

1. **Podstawowe funkcje AI**
    - Proste sugestie terminów wydarzeń
    - Podstawowe propozycje zadań do wykonania
2. **Integracja z natywnymi kalendarzami**
    - Import wydarzeń z kalendarzy systemowych
    - Eksport wydarzeń do kalendarzy systemowych
3. **Podstawowa współpraca między użytkownikami**
    - Udostępnianie wydarzeń innym użytkownikom
    - Zapraszanie do wspólnych wydarzeń
4. **Podstawowe szablony wydarzeń (presety)**
    - Kilka predefiniowanych szablonów (spotkanie, impreza, zakupy)
    - Możliwość wypełniania szablonów własnymi danymi
5. **Wsparcie dla osób z niepełnosprawnościami** 
    - Dodatkowe udogodnienia
    - Alternatywne schematy kolory

## Could Have (Może być)

Te funkcjonalności byłyby mile widziane, ale można je dodać w późniejszych wersjach:

1. **Zaawansowane funkcje AI**
    - Dynamiczne dostosowanie do zmian w harmonogramie
    - Uczenie się preferencji użytkownika
    - Zaawansowane algorytmy sugerowania terminów
2. **Habit Tracker**
    - Śledzenie regularnych nawyków
    - Statystyki i analityka postępów
    - Powiadomienia motywacyjne
3. **Whiteboard do organizacji myśli**
    - Miejsce na notatki i burze mózgów
    - Integracja z kalendarzem i listą zadań
4. **Zaawansowana współpraca przy projektach**
    - Współdzielone listy zadań
    - Śledzenie postępów członków zespołu
    - Komunikacja w obrębie projektu
5. **Rozszerzone szablony wydarzeń**
    - Możliwość tworzenia własnych szablonów
    - Biblioteka szablonów społeczności
6. **Wersja webowa aplikacji**
    - Dostęp do podstawowych funkcji przez przeglądarkę

## Won't Have (Nie będzie — przynajmniej w pierwszej wersji)

Te funkcjonalności odkładamy na przyszłość lub rezygnujemy z nich:

1. **Rozbudowany system komunikacji wewnątrz aplikacji**
    - Chat
    - Wideokonferencje
2. **Zaawansowane funkcje zarządzania projektami**
    - Zaawansowana analityka projektów
3. **Integracja z zewnętrznymi narzędziami projektowymi**
    - Jira, Trello, Asana itp.
    - (można rozważyć w przyszłości przez API)
4. **Zaawansowane funkcje rozliczania i fakturowania**
    - Śledzenie czasu pracy
    - Generowanie faktur
5. **Własny silnik AI**
    - Na obecnym etapie lepiej wykorzystać istniejące API (np. OpenAI)

---

# Diagram przypadków użycia

![image.png](image.png)

# Szczegółowy opis przypadków użycia TaskerAI

## 1. Zarządzanie kontem

**Nazwa przypadku:** Zarządzanie kontem użytkownika

**Opis:** Przypadek użycia obejmuje wszystkie operacje związane z zarządzaniem kontem użytkownika w systemie, włącznie z rejestracją, logowaniem, edycją profilu i ustawieniami preferencji.

**Aktor główny:** Actor (Użytkownik)

**Wyzwalacz:** Użytkownik uruchamia aplikację po raz pierwszy lub wybiera opcję zarządzania kontem.

**Scenariusz główny:**

1. Użytkownik wybiera opcję utworzenia nowego konta lub logowania do istniejącego.
2. System wyświetla odpowiedni formularz (rejestracji lub logowania).
3. Użytkownik wprowadza wymagane dane.
4. System weryfikuje poprawność danych.
5. System tworzy nowe konto lub loguje użytkownika.
6. System wyświetla główny ekran aplikacji.

## 2. Zarządzanie listą zadań

**Nazwa przypadku:** Zarządzanie listą zadań (Todo)

**Opis:** Przypadek użycia obejmuje tworzenie, edycję, usuwanie i organizowanie zadań na liście Todo, wraz z nadawaniem im priorytetów, terminów i kategorii.

**Aktor główny:** Actor (Użytkownik)

**Wyzwalacz:** Użytkownik wybiera opcję zarządzania listą zadań.

**Scenariusz główny:**

1. Użytkownik przechodzi do widoku listy zadań.
2. Użytkownik wybiera opcję dodania nowego zadania lub wybiera istniejące zadanie do edycji.
3. System wyświetla formularz dodawania/edycji zadania.
4. Użytkownik wprowadza lub modyfikuje szczegóły zadania.
5. Użytkownik zatwierdza zmiany.
6. System zapisuje nowe lub zaktualizowane zadanie na liście.

## 3. Tworzenie wydarzeń

**Nazwa przypadku:** Tworzenie wydarzeń w kalendarzu

**Opis:** Przypadek użycia obejmuje tworzenie, edycję i usuwanie wydarzeń w kalendarzu z określeniem daty, czasu, miejsca i uczestników.

**Aktor główny:** Actor (Użytkownik)

**Wyzwalacz:** Użytkownik wybiera opcję tworzenia lub edycji wydarzenia w kalendarzu.

**Scenariusz główny:**

1. Użytkownik przechodzi do widoku kalendarza.
2. Użytkownik wybiera datę i czas lub bezpośrednio opcję dodania nowego wydarzenia.
3. System wyświetla formularz tworzenia wydarzenia.
4. Użytkownik wprowadza szczegóły wydarzenia (tytuł, data, czas, miejsce, opis).
5. Użytkownik zatwierdza utworzenie wydarzenia.
6. System zapisuje wydarzenie w kalendarzu.

## 4. Tworzenie wspólnych zadań

**Nazwa przypadku:** Tworzenie i zarządzanie wspólnymi zadaniami

**Opis:** Przypadek użycia obejmuje tworzenie zadań, które mogą być współdzielone między użytkownikami, przydzielanie odpowiedzialności i śledzenie postępu wykonania.

**Aktor główny:** Actor (Użytkownik)

**Wyzwalacz:** Użytkownik wybiera opcję utworzenia wspólnego zadania lub projektu.

**Scenariusz główny:**

1. Użytkownik wybiera opcję utworzenia wspólnego zadania.
2. System wyświetla formularz tworzenia zadania.
3. Użytkownik wprowadza szczegóły zadania i wybiera osoby, z którymi chce je współdzielić.
4. Użytkownik określa uprawnienia dla innych uczestników (podgląd, edycja).
5. Użytkownik zatwierdza utworzenie wspólnego zadania.
6. System zapisuje zadanie i wysyła powiadomienia do wybranych osób.
7. Wybrani użytkownicy widzą zadanie w swoich listach.

## 5. Synchronizacja z kalendarzami

**Nazwa przypadku:** Synchronizacja z zewnętrznymi kalendarzami

**Opis:** Przypadek użycia obejmuje konfigurację i przeprowadzenie synchronizacji wydarzeń między aplikacją a zewnętrznymi kalendarzami (Google, Apple, Outlook).

**Aktor główny:** Administrator

**Wyzwalacz:** Synchronizacja uruchamiana jest automatycznie według harmonogramu aplikacji.

**Scenariusz główny:**

1. System prosi o uwierzytelnienie i autoryzację dostępu.
2. Użytkownik autoryzuje dostęp.
3. Użytkownik konfiguruje opcje synchronizacji (kierunek, częstotliwość).
4. System przeprowadza początkową synchronizację.
5. System potwierdza zakończenie procesu.

## 6. Korzystanie z szablonów

**Nazwa przypadku:** Korzystanie z predefiniowanych szablonów

**Opis:** Przypadek użycia obejmuje wybór i zastosowanie gotowych szablonów do szybszego tworzenia wydarzeń lub list zadań o powtarzalnej strukturze.

**Aktor główny:** Actor (Użytkownik)

**Wyzwalacz:** Użytkownik wybiera opcję użycia szablonu podczas tworzenia wydarzenia lub listy zadań.

**Scenariusz główny:**

1. Użytkownik rozpoczyna tworzenie nowego wydarzenia lub listy zadań.
2. Użytkownik wybiera opcję "Użyj szablonu".
3. System wyświetla dostępne szablony.
4. Użytkownik wybiera odpowiedni szablon.
5. System wypełnia formularz danymi z szablonu.
6. Użytkownik dostosowuje szczegóły według potrzeb.
7. Użytkownik zatwierdza utworzenie wydarzenia/listy zadań.
8. System zapisuje nowy element.

**Relacja:** <<Extends>> Zarządzanie listą zadań - ten przypadek użycia rozszerza podstawową funkcjonalność zarządzania listą zadań.

## 7. Wymiana informacji z zewnętrznym kalendarzem

**Nazwa przypadku:** Wymiana informacji z zewnętrznym kalendarzem

**Opis:** Przypadek użycia obejmuje eksport i import konkretnych wydarzeń do/z zewnętrznych systemów kalendarzy, w przeciwieństwie do pełnej synchronizacji.

**Aktor główny:** Administrator

**Wyzwalacz:** Administrator inicjuje proces wymiany danych lub jest on uruchamiany automatycznie.

**Scenariusz główny:**

1. Administrator wybiera opcję wymiany danych z zewnętrznym kalendarzem.
2. System wyświetla dostępne zewnętrzne źródła danych.
3. Administrator wybiera źródło i konfiguruje parametry wymiany.
4. Administrator wybiera konkretne wydarzenia do eksportu/importu.
5. System przeprowadza wymianę danych.
6. System raportuje status operacji.

## 8. Sugestie AI

**Nazwa przypadku:** Otrzymywanie i przetwarzanie sugestii AI

**Opis:** Przypadek użycia obejmuje generowanie przez system AI inteligentnych sugestii dotyczących planowania, organizacji zadań i optymalizacji harmonogramu.

**Aktor główny:** System AI

**Wyzwalacz:** Użytkownik tworzy nowe wydarzenie/zadanie lub system AI wykrywa wzorce, które mogą prowadzić do optymalizacji.

**Scenariusz główny:**

1. System AI analizuje dane użytkownika (kalendarz, zadania, preferencje).
2. System AI generuje inteligentne sugestie.
3. System prezentuje sugestie użytkownikowi.
4. Użytkownik przegląda sugestie.
5. Użytkownik akceptuje, modyfikuje lub odrzuca sugestie.
6. System stosuje zaakceptowane zmiany.
7. System uczy się na podstawie reakcji użytkownika.

## 9. Aktualizacja harmonogramu

**Nazwa przypadku:** Dynamiczna aktualizacja harmonogramu

**Opis:** Przypadek użycia obejmuje automatyczne dostosowywanie harmonogramu w odpowiedzi na zmiany, konflikty lub nowe informacje.

**Aktor główny:** System AI

**Wyzwalacz:** Wykrycie konfliktu w harmonogramie, odwołanie lub przesunięcie wydarzenia, dodanie nowego zadania o wysokim priorytecie.

**Scenariusz główny:**

1. System wykrywa zmianę, która wpływa na bieżący harmonogram.
2. System analizuje wpływ zmiany na pozostałe zadania i wydarzenia.
3. System generuje propozycje dostosowania harmonogramu.
4. System prezentuje propozycje użytkownikowi.
5. Użytkownik przegląda i zatwierdza zmiany.
6. System aktualizuje kalendarz i listy zadań.
7. System powiadamia zainteresowane osoby o zmianach.

**Relacja:** <<Includes>> Sugestie AI - ten przypadek użycia zawiera w sobie funkcjonalność Sugestii AI.

---

# Wymagania Funkcjonalne dla TaskerAI

## 1. Zarządzanie Użytkownikami i Kontami

### WF-1.1: Rejestracja i logowanie

- System musi umożliwiać użytkownikom utworzenie nowego konta
- System musi umożliwiać użytkownikom logowanie za pomocą adresu e-mail i hasła
- System powinien wspierać logowanie za pomocą kont zewnętrznych (Google, Apple, itd.)
- System musi zapewniać funkcjonalność odzyskiwania zapomnianego hasła

### WF-1.2: Zarządzanie profilem

- Użytkownicy muszą mieć możliwość edycji swoich danych profilowych
- Użytkownicy muszą mieć możliwość ustawienia preferencji odnośnie powiadomień
- Użytkownicy muszą mieć możliwość zarządzania połączeniami z zewnętrznymi API
- Użytkownicy muszą mieć możliwość usunięcia swojego konta

## 2. Zarządzanie Kalendarzem

### WF-2.1: Widok kalendarza

- System musi oferować różne widoki kalendarza (dzienny, tygodniowy, miesięczny)
- System musi wyświetlać wszystkie wydarzenia w odpowiednich przedziałach czasowych
- System musi wyróżniać wizualnie różne typy wydarzeń
- System musi umożliwiać filtrowanie wydarzeń według kategorii

### WF-2.2: Tworzenie i edycja wydarzeń

- Użytkownicy muszą mieć możliwość tworzenia nowych wydarzeń
- System musi pozwalać na określenie daty, czasu rozpoczęcia i zakończenia wydarzenia
- System musi umożliwiać dodawanie opisu, lokalizacji i kategorii wydarzenia
- Użytkownicy muszą mieć możliwość edycji i usuwania istniejących wydarzeń
- System musi umożliwiać tworzenie wydarzeń cyklicznych

### WF-2.3: Powiadomienia o wydarzeniach

- System musi wysyłać powiadomienia o nadchodzących wydarzeniach
- Użytkownicy muszą mieć możliwość konfiguracji czasu i sposobu otrzymywania powiadomień
- System musi obsługiwać różne kanały powiadomień (push, wbudowane)

## 3. Zarządzanie Listą Zadań

### WF-3.1: Tworzenie i organizacja zadań

- Użytkownicy muszą mieć możliwość tworzenia nowych zadań
- System musi umożliwiać określenie terminu wykonania, priorytetu i kategorii zadania
- Użytkownicy muszą mieć możliwość grupowania zadań w listy i kategorie
- System musi pozwalać na tworzenie podzadań (zadań zagnieżdżonych)

### WF-3.2: Zarządzanie statusem zadań

- Użytkownicy muszą mieć możliwość oznaczania zadań jako wykonane/niewykonane
- System musi umożliwiać śledzenie postępu wykonania zadania (np. w procentach)
- System musi pozwalać na zmianę priorytetu i terminu zadań
- System musi umożliwiać filtrowanie zadań według statusu, priorytetu i kategorii

### WF-3.3: Integracja z kalendarzem

- Zadania z określonym terminem muszą być automatycznie wyświetlane w kalendarzu
- Zmiany w zadaniach muszą być automatycznie odzwierciedlane w kalendarzu i odwrotnie
- System musi umożliwiać konwersję zadań na wydarzenia kalendarzowe i odwrotnie

## 4. Funkcje AI i Inteligentne Sugestie

### WF-4.1: Inteligentne planowanie

- System musi analizować wzorce użytkownika i sugerować optymalne terminy dla nowych wydarzeń
- System musi proponować reorganizację harmonogramu w przypadku konfliktów lub zmian
- System musi uwzględniać preferencje użytkownika przy generowaniu sugestii

### WF-4.2: Sugestie zadań

- System musi proponować zadania związane z planowanymi wydarzeniami
- System musi generować listy zadań na podstawie typu wydarzenia (np. organizacja imprezy)
- System musi dostosowywać sugestie do historii użytkownika i jego preferencji

### WF-4.3: Dynamiczna adaptacja

- System musi reagować na zmiany w harmonogramie i proponować alternatywne rozwiązania
- System musi uczyć się z wyborów użytkownika, aby poprawiać trafność sugestii
- System musi ostrzegać o potencjalnych konfliktach i proponować rozwiązania

## 5. Współpraca i Udostępnianie

### WF-5.1: Udostępnianie wydarzeń i zadań

- Użytkownicy muszą mieć możliwość udostępniania wydarzeń innym użytkownikom
- System musi pozwalać na określenie uprawnień dla udostępnionych elementów (podgląd, edycja)
- System musi wysyłać powiadomienia o zaproszeniach do wydarzeń/zadań
- Użytkownicy muszą mieć możliwość akceptacji lub odrzucenia zaproszeń

### WF-5.2: Współpraca przy projektach

- System musi umożliwiać tworzenie współdzielonych list zadań
- Użytkownicy muszą mieć możliwość przydzielania zadań do konkretnych osób
- System musi pokazywać status wykonania zadań przez wszystkich uczestników
- System musi umożliwiać komentowanie i dyskusję na temat zadań

### WF-5.3: Planowanie grupowe

- System musi analizować dostępność wszystkich uczestników przy planowaniu wspólnych wydarzeń
- System musi proponować terminy, które są optymalne dla wszystkich uczestników
- System musi umożliwiać głosowanie na preferowane terminy wydarzeń

## 6. Integracja z Zewnętrznymi Systemami

### WF-6.1: Integracja z natywnymi kalendarzami

- System musi umożliwiać importowanie wydarzeń z natywnych kalendarzy (Google, Apple, Outlook)
- System musi umożliwiać eksportowanie wydarzeń do natywnych kalendarzy
- System musi obsługiwać dwukierunkową synchronizację z zewnętrznymi kalendarzami

### WF-6.2: Integracja z usługami AI

- System musi umożliwiać podłączenie zewnętrznych API AI (np. OpenAI)
- System musi właściwie wykorzystywać zewnętrzne API do generowania sugestii
- System musi zapewniać fallback w przypadku niedostępności zewnętrznego API

### WF-6.3: Eksport i import danych

- System musi umożliwiać eksport danych użytkownika w standardowych formatach (iCal, CSV)
- System musi umożliwiać import danych z zewnętrznych źródeł
- System musi właściwie obsługiwać konflikty podczas importu danych

## 7. Szablony i Presety

### WF-7.1: Korzystanie z szablonów

- System musi oferować predefiniowane szablony dla różnych typów wydarzeń i list zadań
- Użytkownicy muszą mieć możliwość wyboru i dostosowania szablonów
- System musi właściwie wypełniać szczegóły wydarzenia/zadania na podstawie wybranego szablonu

### WF-7.2: Tworzenie własnych szablonów

- Użytkownicy muszą mieć możliwość tworzenia własnych szablonów
- System musi umożliwiać zapisywanie istniejących wydarzeń/zadań jako szablony
- Użytkownicy muszą mieć możliwość edycji i usuwania swoich szablonów

## 8. Habit Tracker

### WF-8.1: Definiowanie nawyków

- Użytkownicy muszą mieć możliwość definiowania nawyków do śledzenia
- System musi umożliwiać określenie częstotliwości i czasu trwania nawyku
- System musi pozwalać na ustawienie przypomnień dla nawyków

### WF-8.2: Śledzenie postępów

- Użytkownicy muszą mieć możliwość oznaczania wykonania nawyku
- System musi generować statystyki i wizualizacje postępów
- System musi pokazywać serie (streak) i wzorce wykonywania nawyków

## 9. Dostępność i Interfejs

### WF-9.1: Wsparcie dla daltonistów

- System musi oferować alternatywne schematy kolorów dla osób z zaburzeniami widzenia kolorów
- System musi używać dodatkowych oznaczeń graficznych, nie polegając wyłącznie na kolorach
- System musi zapewniać odpowiedni kontrast interfejsu

### WF-9.2: Wieloplatformowość

- System musi działać poprawnie na urządzeniach mobilnych (iOS, Android)
- System musi działać poprawnie w przeglądarce internetowej
- System musi zapewniać spójne doświadczenie na wszystkich platformach

## 10. Administracja i Bezpieczeństwo

### WF-10.1: Zarządzanie systemem

- Administrator musi mieć możliwość zarządzania kontami użytkowników
- Administrator musi mieć dostęp do statystyk i metryk systemu
- Administrator musi mieć możliwość konfiguracji globalnych ustawień systemu

### WF-10.2: Zarządzanie kluczami API

- System musi umożliwiać konfigurację kluczy API dla zewnętrznych usług
- Administrator musi mieć możliwość zarządzania dostępem do zewnętrznych API
- System musi monitorować wykorzystanie kluczy API i limity

# Wymagania Niefunkcjonalne dla TaskerAI

## 1. Wymagania Wydajnościowe

### WN-1.1: Czas odpowiedzi

- System musi odpowiadać na standardowe zapytania użytkownika w czasie krótszym niż 1 sekunda
- Operacje wymagające przetwarzania AI nie powinny trwać dłużej niż 3 sekundy
- Generowanie sugestii AI nie powinno przekraczać 5 sekund
- Synchronizacja z zewnętrznymi kalendarzami nie powinna przekraczać 10 sekund

### WN-1.2: Skalowalność

- System musi obsługiwać co najmniej 100 000 aktywnych użytkowników dziennie
- System musi obsługiwać co najmniej 1 000 równoczesnych użytkowników
- System musi zachować wydajność przy przeciętnie 500 wydarzeniach i 1000 zadaniach na użytkownika
- System musi efektywnie skalować się wraz ze wzrostem liczby użytkowników

### WN-1.3: Dostępność

- System musi być dostępny przez 99,9% czasu (dopuszczalny czas niedostępności: 8,76 godzin rocznie)
- Planowane przerwy techniczne muszą być ogłaszane z co najmniej 24-godzinnym wyprzedzeniem
- System musi mieć zaimplementowane mechanizmy automatycznego odzyskiwania po awarii

## 2. Wymagania Bezpieczeństwa

### WN-2.1: Ochrona danych

- Wszystkie dane osobowe użytkowników muszą być przechowywane w postaci zaszyfrowanej
- System musi umożliwiać użytkownikom eksport i usunięcie swoich danych zgodnie z przepisami

### WN-2.2: Uwierzytelnianie i autoryzacja

- System musi wymuszać silne hasła (minimum 8 znaków, zawierające duże i małe litery, cyfry, znaki specjalne)
- System musi prawidłowo zarządzać sesjami użytkowników, z automatycznym wylogowaniem po czasie bezczynności
- System musi implementować kontrolę dostępu opartą na rolach (RBAC)

## 3. Wymagania Niezawodności

### WN-3.1: Odporność na błędy

- System musi zapewniać mechanizmy automatycznego odzyskiwania z błędów
- System musi zachowywać dane użytkownika w przypadku awarii
- System musi zapewnić, że żadne dane użytkownika nie zostaną utracone w wyniku błędów

### WN-3.2: Odporność na obciążenie

- System musi zachować stabilność przy nagłym wzroście liczby użytkowników (do 200% normalnego obciążenia)
- System musi implementować mechanizmy ograniczania liczby zapytań (rate limiting)
- System musi zapewniać równomierne rozłożenie obciążenia między serwerami

## 4. Wymagania Użyteczności

### WN-4.1: Interfejs użytkownika

- Interfejs użytkownika musi być intuicyjny i przyjazny dla użytkowników o różnym poziomie zaawansowania
- System musi oferować przejrzysty i spójny interfejs na wszystkich platformach
- System musi zapewniać responsywny design dostosowany do różnych rozmiarów ekranów
- Krytyczne funkcje aplikacji nie powinny wymagać więcej niż 3 interakcje użytkownika

### WN-4.2: Dostępność (accessibility)

- System musi spełniać standardy WCAG 2.1 na poziomie AA
- System musi być kompatybilny z czytnikami ekranowymi i innymi technologiami wspomagającymi
- System musi zapewniać alternatywne metody interakcji dla użytkowników z różnymi niepełnosprawnościami
- System musi oferować tryb pracy dla osób z zaburzeniami widzenia kolorów

### WN-4.3: Lokalizacja i języki

- System musi obsługiwać co najmniej język polski i angielski
- System powinien umożliwiać łatwe dodawanie nowych tłumaczeń
- System musi prawidłowo obsługiwać różne formaty dat, czasów i walut zgodnie z lokalizacją użytkownika

## 5. Wymagania Dotyczące Rozwoju i Utrzymania

### WN-5.1: Modularność

- System musi być zbudowany w oparciu o architekturę modułową
- Dodawanie nowych funkcjonalności nie powinno wymagać znaczących zmian w istniejącym kodzie
- System musi umożliwiać niezależne aktualizowanie poszczególnych komponentów

### WN-5.2: Testowalność

- Kod systemu musi być pokryty testami jednostkowymi w co najmniej 20%
- System musi posiadać zautomatyzowane testy integracyjne i end-to-end
- System musi umożliwiać łatwe testowanie nowych funkcjonalności w izolowanym środowisku

### WN-5.3: Dokumentacja

- System musi posiadać kompletną dokumentację techniczną
- System musi posiadać dokumentację użytkownika, w tym samouczki i sekcję FAQ
- Dokumen*tacja musi być aktualizowana przy każdej znacz*ącej zmianie w systemie

## 6. Wymagania Technologiczne

### WN-6.1: Framework i technologie

- System musi być zbudowany przy użyciu frameworka Flutter
- Backend systemu powinien być oparty na skalowalnych technologiach chmurowych
- System musi wykorzystywać nowoczesne bazy danych zdolne do efektywnego przechowywania i wyszukiwania dużej ilości danych

### WN-6.2: Integracje

- System musi zapewniać standardowe API (REST/GraphQL) umożliwiające integrację z zewnętrznymi systemami
- System musi obsługiwać standardowe formaty wymiany danych (JSON, XML, CSV, iCal)
- System musi umożliwiać łatwą integrację z popularnymi usługami AI

### WN-6.3: Offline i synchronizacja

- Aplikacja mobilna musi oferować podstawową funkcjonalność w trybie offline
- System musi zapewniać efektywną synchronizację danych po przywróceniu połączenia
- System musi prawidłowo rozwiązywać konflikty powstałe podczas synchronizacji

## 7. Wymagania Dotyczące Danych

### WN-7.1: Przechowywanie danych

- Dane użytkowników muszą być przechowywane w chmurze z odpowiednią redundancją
- System musi efektywnie zarządzać pamięcią podręczną (cache) w celu optymalizacji wydajności
- System musi implementować odpowiednie strategie archiwizacji starszych danych

### WN-7.2: Jakość danych

- System musi zapewniać integralność i spójność danych we wszystkich komponentach
- System musi weryfikować poprawność danych wprowadzanych przez użytkowników
- System musi zapobiegać utracie danych podczas transferu między komponentami

### WN-7.3: Analiza danych

- System musi zbierać anonimowe dane o użytkowaniu w celu poprawy funkcjonalności
- System musi zapewniać narzędzia do analizy wzorców użytkowania
- System musi umożliwiać użytkownikom kontrolę nad tym, jakie dane są zbierane

---

# Raport z programu Jira

![image1.png](image1.png)