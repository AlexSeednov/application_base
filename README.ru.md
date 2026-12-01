[English](README.md) | **Русский**

Единая основа для Flutter-приложений на базе
[особой архитектуры](https://miro.com/app/board/uXjVNJVBM3o=/?share_link_id=771428578014)

## Возможности

Пока включает:
* [Параметры анализа](#параметры-анализа)
* [Флейвор](#флейвор)
* [GetIt](#getit)
* [Логгер](#логгер)
* [Утилиты навигации](#утилиты-навигации)
* [Взаимодействие с API](#взаимодействие-с-api)
* [Онлайн и офлайн](#онлайн-и-офлайн)
* [Жизненный цикл приложения](#жизненный-цикл-приложения)
* [Сервис локального хранилища](#сервис-локального-хранилища)
* [Открытие ссылок](#открытие-ссылок)
* [Поделиться](#поделиться)
* [Тактильная отдача](#тактильная-отдача)
* [Буфер обмена](#буфер-обмена)
* [Страница в магазине приложений](#страница-в-магазине-приложений)
* [Идентификаторы](#идентификаторы)
* [Локаль приложения](#локаль-приложения)
* [Фото в HEIC](#фото-в-heic)
* [Виджеты](#виджеты)
* [Шторки](#шторки)
* [Веб](#веб)

## Поддерживаемые платформы

* Android
* iOS
* Linux — пока не протестирован
* macOS — пока не протестирован
* Web
* Windows — пока не протестирован

## Требования

Основаны на минимальных требованиях всех используемых пакетов.

[Информация](https://docs.flutter.dev/release/archive) о совместимости версий
Flutter и Dart

* Flutter >=3.44.4
* Dart >=3.12.2
* iOS >=13.0 — url_launcher_ios ^6.3.5
* macOS >=10.15 — url_launcher_macos ^3.2.4
* Android compileSDK 36 — Flutter ^3.35.0
* Java 17 — connectivity_plus ^6.0.1
* Android Gradle Plugin >=8.12.1 — connectivity_plus ^7.0.0
* Gradle wrapper >=8.13 — connectivity_plus ^7.0.0
* Kotlin >=2.2.0 — connectivity_plus ^7.0.0

## Журнал изменений

Все заметки о выпусках собраны в
[журнале изменений](https://github.com/AlexSeednov/application_base/blob/main/CHANGELOG.md)

## Использование

Добавьте в pubspec.yaml своего пакета строку вроде этой (и выполните неявный
flutter pub get):

```yaml
dependencies:
  # All platform supported
  application_base:
    git:
      url: https://github.com/AlexSeednov/application_base
      tag_pattern: v{{version}}
    version: 0.5.8
```

Пакет регистрирует свои сервисы через модуль микропакета injectable.
Подключите его к своему сервис-локатору, добавив модуль в ваш `@InjectableInit`:

```dart
import 'package:application_base/core/service/service_locator.dart';
import 'package:application_base/core/service/service_locator.module.dart';

@InjectableInit(
  externalPackageModulesBefore: [ExternalModule(ApplicationBasePackageModule)],
)
Future<void> configureDependencies() => getIt.init();
```

Когда подключены внешние модули пакетов, `getIt.init()` становится
асинхронным, поэтому при запуске его нужно **дождаться** (`await`). После этого
вызовите `ApplicationBase.prepare();` — он выполняет шаг после DI (флейвор +
жизненный цикл) и обращается к `getIt<LifecycleService>()`, поэтому должен
запускаться ПОСЛЕ того, как `getIt.init()` завершился.

Важно: не забудьте вызвать `WidgetsFlutterBinding.ensureInitialized();`
перед подготовкой.

## Параметры анализа

Создайте файл `analysis_options.yaml` в корне пакета (рядом с файлом
`pubspec.yaml`) и подключите в нём
`include: package:application_base/analysis_options.yaml`.

Пример файла `analysis_options.yaml`:

```yaml
# This file configures the analyzer, which statically analyzes Dart code to
# check for errors, warnings, and lints.
#
# The issues identified by the analyzer are surfaced in the UI of Dart-enabled
# IDEs (https://dart.dev/tools#ides-and-editors). The analyzer can also be
# invoked from the command line by running `flutter analyze`.
#
# Additional information about this file can be found at
# https://dart.dev/guides/language/analysis-options
#
# Full list of rules can be found at https://dart.dev/tools/linter-rules
#
# To get a preview of the proposed changes run
# dart fix --dry-run
#
# To apply the changes run
# dart fix --apply
include: package:application_base/analysis_options.yaml
```

## Флейвор

Заранее созданные флейворы `Development`, `Stage` и `Production` с публичным
геттером `flavor`. У каждого флейвора есть короткое имя `name` (`Dev` / `Stage` /
`Prod`), которое используют логгер и [`BannerPro`](#виджеты), — короткое, потому
что лента баннера узкая и обрезает длинное слово.

Его можно задать прямо при подготовке пакета:

```dart
import 'package:application_base/application_base.dart';
import 'package:application_base/core/const/flavor_type.dart';

ApplicationBase.prepare(currentFlavor: FlavorDevelopment());
```

или в любом нужном месте через сеттер:

```dart
import 'package:application_base/core/const/flavor_type.dart';
import 'package:application_base/core/service/configuration_service.dart';

flavor = FlavorDevelopment();
```

Примечание: настоятельно не рекомендуется менять флейвор во время работы
приложения. Задайте его один раз при запуске.

## GetIt

Основан на [get_it](https://pub.dev/packages/get_it)

### Сервисы пакета

Пакет регистрирует собственные сервисы через модуль микропакета injectable
(`ApplicationBasePackageModule`, генерируется в `service_locator.module.dart`;
как его подключить — см. [Использование](#использование)). Каждый сервис —
синглтон, которым владеет getIt: класс помечается `@lazySingleton` или, чтобы
привязать контракт к его реализации, `@LazySingleton(as: Contract)`.
Зависимости передаются через конструктор (constructor injection), который
помечен `@visibleForTesting`, чтобы вне тестов нельзя было создать второй
экземпляр. Владение устроено одинаково для всех, поэтому отдельные классы это
примечание не повторяют.

1. Зарегистрируйте сервис аннотацией injectable — саму регистрацию
генерирует `build_runner`, вручную её не пишут:

```dart
import 'package:injectable/injectable.dart';
import 'package:meta/meta.dart';

@lazySingleton
final class AwesomeService {
  @visibleForTesting
  AwesomeService();

  void makeMagic() {}
}
```

2. И используйте его:

```dart
import 'package:application_base/core/service/service_locator.dart';

getIt<AwesomeService>().makeMagic();
```

3. Проверка циклических зависимостей getIt — `getit_check`:

`getit_check` — статический анализатор, который поставляется вместе с пакетом
как исполняемый файл. Он сканирует `lib/` вашего проекта, находит классы,
зарегистрированные через аннотации `injectable` (`@lazySingleton`, `@singleton`,
`@injectable` и их конструкторные формы `@LazySingleton(as: X)`,
`@Singleton(as: X)`, `@Injectable(as: X)`), собирает все обращения к getIt
внутри них — `getIt<T>()`, `getIt.get<T>()`, `getIt.getAsync<T>()`,
`GetIt.I<T>()`, `GetIt.instance<T>()`, `GetIt.I.get<T>()`, — строит
ориентированный граф и сообщает о циклических зависимостях, ранжируя их по
серьёзности.

Запускайте из корня проекта:

```bash
dart run application_base:getit_check
dart run application_base:getit_check --verbose   # dump every registered class
                                                  # and its outgoing edges
dart run application_base:getit_check --no-color  # disable ANSI colors
dart run application_base:getit_check --ascii     # ASCII-only glyphs (for
                                                  # terminals without UTF-8)
```

Отчёт сгруппирован по серьёзности (HIGH, MEDIUM, LOW), каждый цикл
нарисован лесенкой с цветными стрелками `eager` / `lazy`, к каждому циклу
прилагается однострочная подсказка по исправлению, а классы, которые участвуют
в двух и более циклах, помечены `[hot: N cycles]`, чтобы главные нарушители
сразу бросались в глаза. Итоговая рамка в конце сводит цифры вместе. Цвета
автоматически отключаются, если stdout — не TTY, и учитывают переменную
окружения `NO_COLOR`.

Классификация рёбер:

* **eager** — `getIt<X>()` вызывается во время конструирования (инициализатор
  поля, тело конструктора или список инициализации конструктора).
* **lazy** — `getIt<X>()` вызывается только из тела метода/геттера/сеттера
  (или из инициализатора статического либо `late`-поля, который выполняется
  при первом обращении).

Серьёзность цикла:

* **HIGH** — все рёбра eager: создание любого участника переполняет стек.
* **MEDIUM** — eager- и lazy-рёбра вперемешку: создание безопасно, если только
  конструктор на цикле не вызывает метод, который идёт по lazy-ребру. Обычное
  исправление HIGH-цикла — сделать одно ребро ленивым — как раз оставляет
  MEDIUM.
* **LOW** — только lazy-рёбра: всё равно подозрительно, но стреляет лишь
  тогда, когда вызовы случайно пересекутся по времени.

Кроме того, инструмент отмечает дублирующиеся регистрации (несколько классов
претендуют на одно и то же имя в `getIt`) и сообщает об ошибках разбора по
каждому файлу. Код выхода — `0` на чистом графе, `1`, если найдены циклы, и `2`,
если не удалось найти `lib/`, — так что его можно использовать как проверку
в CI:

```bash
dart run application_base:getit_check || exit 1
```

Ограничения: вызовы `getIt<T>()` внутри миксинов не приписываются классам,
которые подключают эти миксины через `with`; анализ чисто статический, поэтому
каждый `getIt<T>()`, найденный в AST, считается потенциальной зависимостью
независимо от потока управления; локатор под другим именем (`sl<T>()`, поле
с экземпляром `GetIt`) инструмент не видит.

## Логгер

Основан на [Logger](https://pub.dev/packages/logger)

Для логирования в удалённые системы (Crashlytics, Sentry или что-то ещё)
просто задайте `logInfoRemote` и `logErrorRemote`:

```dart
///
void _logInfo({required String information}) => 
    SomeRemoteService.log(information);
///
void _logError({required String error, StackTrace? stack}) => 
    SomeRemoteService.report(error, stack);

void prepare(){
    logInfoRemote = _logInfo;
    logErrorRemote = _logError;
}
```

Обработчик ошибок получает стек-трейс отдельным аргументом: сервисы отчётов
группируют ошибки по фреймам, поэтому обработчику, которому достаётся только
текст, пришлось бы синтезировать трейс в месте отправки и сваливать несвязанные
ошибки в одну группу.

Для локального логирования ошибок можно задать User ID:

```dart
///
void setUser() {
    /// Set user in logger
    loggerUserId = userId;
}
```

И используйте логгер везде, где нужно:

```dart
logInfo(info: 'Interesting information');
logError(error: 'Some error happened');
logError(error: 'Some error happened', stack: stackTrace);
```

Также есть **LoggingMixin** — для удобных именованных логов в классах. Просто
подмешайте его и используйте:

```dart
final class SomeService with LoggingMixin {
  /// Name for logger
  @override
  String logName = 'Some Service';

  /// Example function
  Future<void> example() async {

    /// Do some stuff
    
    logNamedInfo(info: 'done'); // Will log `Some Service: done`

    /// or

    logNamedError(error: 'broken'); // Will log `Some Service: broken`
  }
}
```

## Утилиты навигации

Основаны на [AutoRoute](https://pub.dev/packages/auto_route)

При подготовке приложения нужно создать `RootStackRouter` на основе
`navigatorKey`:

1. Создайте экземпляр роутера

```dart
import 'package:application_base/presentation/navigation/guard/authentication_guard.dart';
import 'package:application_base/presentation/navigation/navigation_service.dart';

///
final routerInstance = RouterPro(
  authenticationGuard: AuthenticationGuard(
    authorizationRoute: const AuthRoute(),// Your default non-authorized route
  ),
  navigatorKey: navigatorKey,
);
```

2. Также можно создать `routerConfig` с готовыми `Access checker` и
`Observer`:

```dart
///
final RouterConfig<UrlState> routerConfig = routerInstance.config(
    reevaluateListenable: getIt<AccessVM>(),
    navigatorObservers: () => [
        NavigatorObserverPro(),
    ],
);
```

и использовать его как `routerConfig` приложения

```dart
MaterialApp.router(
    /// ...
    routerConfig: routerConfig,
    /// ...
)
```

Теперь популярные функции навигации можно вызывать прямо из
`navigation_service.dart`:

```dart
/// Adds a new entry to the screens stack
Future<void> pushScreen({required PageRouteInfo<dynamic> route});

/// Adds a new entry to the screens stack by using path
Future<void> pushPath({required String path});

/// Pops the last screen of the visible stack unless it is the only entry
Future<void> popScreen({bool? result});

/// Calls pop on the controller with the top-most visible page — the same
/// call as popScreen, kept for existing callers
void popTopScreen({bool? result});

/// Pops the current screen of the visible stack regardless of whether it is
/// the last one there or of what its PopScopes say
void popScreenForced({bool? result});

/// Keeps popping routes until route with provided name is found,
/// in whichever stack holds it
void popUntilScreenWithName({required String routeName});

/// Pops until provided route, if it already exists in stack
/// else adds it to the stack (good for web Apps)
Future<void> navigateScreen({required PageRouteInfo<dynamic> route});

/// Pops until provided path, if it already exists in stack
/// else adds it to the stack
Future<void> navigatePath({required String path});

/// Removes last entry in stack and pushes provided route.
/// if last entry == provided route screen will just be updated
Future<void> replaceScreen({required PageRouteInfo<dynamic> route});

/// This's like providing a completely new stack as it rebuilds the stack
/// with the passed route.
/// Entry might just update if already exist
Future<void> replaceAllScreen({required PageRouteInfo<dynamic> route});
```

Также есть отдельная функция для снятия фокуса и геттеры для ключа
навигатора, актуальных контекста и роутера и имени текущего экрана:

```dart
/// Key for navigation without requiring context
GlobalKey<NavigatorState> get navigatorKey;

/// Router for direct usage of full auto_route functionality
StackRouter? get actualRouter;

/// Actual context for everywhere accessibility
BuildContext? get actualContext;

/// Name of the screen on view: the current route of the top-most router
String? get currentRouteName;

/// Drops the focus from the focused node by moving the primary focus to its
/// scope
void unfocus();
```

Каждая смена экрана и вкладки автоматически логируется через `NavigatorObserverPro`.

Навигатор автоматически проверяет доступность экранов через `AuthenticationGuard`
и `AccessVM`. Для этого нужно создать `AuthenticationGuard` и добавить его
в `routes`:

```dart
import 'package:application_base/presentation/navigation/guard/authentication_guard.dart';
import 'package:auto_route/auto_route.dart';

class RouterPro extends RootStackRouter {
  ///
  RouterPro({
    required this.authenticationGuard,
    super.navigatorKey,
  });

  ///
  final AuthenticationGuard authenticationGuard;

  ///
  @override
  List<AutoRoute> get routes => [
        /// Authorization screen - accessible without authorization
        AdaptiveRoute<void>(
          path: 'authorization',
          page: AuthorizationRoute.page,
        ),

        /// Main screen - authorization required
        AdaptiveRoute<void>(
          initial: true,
          path: '/',
          page: MainRoute.page,
          guards: [authenticationGuard], // <--
        ),
  ];
}
```

Теперь доступ можно **выдать** или **отозвать** в любой момент:

```dart
import 'package:application_base/core/service/service_locator.dart';
import 'package:application_base/presentation/view_model/access_vm.dart';

///
void login(){
    /// ... Do some login stuff ...

    /// Now grant an access
    getIt<AccessVM>().grantAccess();
    
    /// And that's all, navigator will close authorization route automatically
    /// and return to necessary screen
}

///
void logout(){
    /// ... Do some logout stuff ...

    /// Now revoke access
    getIt<AccessVM>().revokeAccess();

    /// And that's all, navigator will open authorization route automatically
    /// and return to the previous screen once access is restored

    /// If you don't need to return to the previous screen, you can do next:    
    getIt<AccessVM>().revokeAccess(needNotify: false);
}
```

### NavigationServicePro (injectable-фасад)

Функции верхнего уровня, описанные выше, читают глобальный `navigatorKey`,
и это привязывает любую VM, которая их вызывает, к смонтированному роутеру.
Чтобы навигацию можно было тестировать, берите зависимостью контракт
`NavigationServicePro`: в тестах регистрируйте записывающий фейк и проверяйте
ветки навигации без прогона дерева виджетов через pump.

Контракт (`push` / `replace` / `replaceAll` / `navigate` / `pop` /
`popForced` / `popUntilRouteName` / `currentRouteName`) находится в
`navigation_service_pro.dart`, реализация `NavigationServiceRouter` — в
`navigation_service_router.dart`. Реализация помечена
`@LazySingleton(as: NavigationServicePro)`, поэтому её регистрирует
`ApplicationBasePackageModule` вместе с остальными сервисами пакета; то же
относится к `UrlLauncherRouter` за контрактом
[`UrlLauncherPro`](#открытие-ссылок). Если модуль подключён, как описано
в [Использовании](#использование), привязывать ничего не нужно: **не
регистрируйте их повторно** в DI своего проекта — getIt отвергает вторую
регистрацию того же типа. Берите контракт через конструктор injectable-класса
или из `getIt<NavigationServicePro>()`:

```dart
import 'package:application_base/presentation/navigation/navigation_service_pro.dart';
import 'package:injectable/injectable.dart';
import 'package:meta/meta.dart';

@lazySingleton
final class SettingsVM {
  @visibleForTesting
  SettingsVM(this._navigation);

  final NavigationServicePro _navigation;

  Future<void> openProfile() => _navigation.push(const ProfileRoute());
}
```

## Взаимодействие с API

На базе [http](https://pub.dev/packages/http). У приложения один сервис
запросов, синглтон-наследник `RequestServiceBase`, и каждое обращение к
бэкенду идёт через него:

```text
typed request → sendBase → ResponseEntity → Entity.parse → null on error
```

### Сервис запросов

Приложение один раз наследует `RequestServiceBase`. Обязателен только
`prepareUri`: он превращает путь в полный адрес. Заголовки (токен и прочее)
тоже собирает наследник и передаёт в `sendBase` при каждом вызове.

```dart
@lazySingleton
final class RequestService extends RequestServiceBase {
  @visibleForTesting
  RequestService();

  @override
  Uri prepareUri({required String path}) =>
      Uri.parse('https://api.example.com/api/v1/$path');

  @disposeMethod
  @override
  void dispose() => super.dispose();

  Future<ResponseEntity?> send(RequestType request) =>
      sendBase(request: request, headers: {'Accept': 'application/json'});
}
```

Что ещё есть у базового класса:

* `@disposeMethod` на переопределении `dispose` обязателен. Базовый класс
  абстрактный и в getIt не зарегистрирован, поэтому при сбросе getIt закрыть
  HTTP-клиент с его keep-alive соединениями может только регистрация вашего
  наследника.
* Таймауты: геттеры `shortTimeout` (3 с), `normalTimeout` (20 с) и
  `longTimeout` (30 с). Переопределите те, что не подходят.
* Сеттер `client` подменяет HTTP-клиент и закрывает прежний. Например, на
  обёртку, которая перехватывает статус каждого ответа.

### Запросы

Запрос — это значение, описывающее один вызов. Типы: `RequestGet`,
`RequestPost`, `RequestPut`, `RequestPatch`, `RequestDelete` и две загрузки
файлов: `RequestPostFormData` (поля multipart плюс файлы `XFile`) и
`RequestPostFile` (один файл потоком как `application/octet-stream`). `path` —
часть адреса после базовой, `body` — готовая JSON-строка:

```dart
final ResponseEntity? response = await getIt<RequestService>().send(
  RequestPost(
    path: 'projects',
    body: jsonEncode(project.toJson()),
    expectedErrorMap: {HttpStatus.conflict: NetworkCustomEvent(data: 'duplicate')},
  ),
);
```

Поля запроса:

* `expectedStatusList` — какие статусы считать успехом. По умолчанию пуст, и
  тогда успех — любой 2xx. Заполняйте его только тогда, когда важен конкретный
  статус, например чтобы самому обработать `404`. Непустой список сверяется
  точно.
* `expectedErrorMap` — `статус → NetworkEvent`: каким событием сообщить о
  сбое вместо общего `NetworkUnexpectedResponse`. Событие может нести `data`,
  например какое из нескольких сообщений показать.
* `silence` — запрос не сообщает ни об успехе, ни об ошибке. Это для фонового
  пинга или предзагрузки, сбой которой пользователю видеть незачем. События,
  которые касаются всего приложения (потеря связи, `401`), уходят всё равно.
* `logging` — запрос пишет в лог отправку и успешный ответ. По умолчанию
  включено. Выключайте у запроса, который повторяется по таймеру, например у
  опроса: иначе каждый тик добавляет в лог две строки. Сбой пишется в лог
  всё равно.
* `durationType` — `short` / `normal` / `long`: с каким таймаутом идёт
  запрос. По умолчанию `normal`, у двух загрузок файлов `long`.

### Результат

`sendBase` никогда не бросает исключений. Если статус ожидаемый, он возвращает
`ResponseEntity` (`body`, `statusCode`, `isOk` и `request` для логов), иначе
`null`. О сбое к этому моменту уже сообщено в `NetworkSubject`, поэтому
вызывающая сторона не показывает своей ошибки, а просто возвращает «нет
результата»:

| Что случилось | Событие |
| --- | --- |
| ожидаемый статус | `NetworkSuccess` |
| `401` | `NetworkUnauthorized` |
| `504`, таймаут, нет сокета, сбой SSL-рукопожатия, `ClientException` в вебе | `NetworkConnectionLost` |
| статус из `expectedErrorMap` | это событие |
| любой другой статус | `NetworkUnexpectedResponse` |
| любое другое исключение | `NetworkUnexpectedError` |

GET-запрос, упавший на оборванном соединении (нет сокета, сбой рукопожатия,
`ClientException`), уходит ещё раз через `retryDelay` (0,5 с, переопределите
геттер). О сбое сервис сообщает, только если не удалась и вторая попытка.
После возврата из фона первый запрос может попасть в keep-alive соединение,
которое сервер давно закрыл. Другие методы не повторяются никогда: если запрос
дошёл до сервера, повтор применил бы его дважды. Таймаут тоже не повторяется:
он уже стоил целого ожидания.

Два параметра `sendBase` дополняют один конкретный вызов, не трогая сам
запрос:

* `extraExpectedStatusList` — принять в этот раз дополнительные статусы.
  Например, `401`, на который сервис хочет ответить обновлением токена, а не
  общей обработкой. Список запроса он дополняет, а не заменяет.
* `extraExpectedErrorMap` — обработчик статусов для всех запросов сервиса,
  чтобы не объявлять его в каждом месте вызова. Например, статус «устаревшая
  версия клиента». Если один и тот же статус описан и здесь, и в запросе,
  действует запись отсюда.

`catchRedirect(uri:, headers:)` возвращает заголовок `Location` редиректа, не
переходя по нему. `null` — редиректа нет или вызов не удался. Оборванное
соединение он повторяет так же, как GET-запрос.

### Разбор ответа

`SafeService` превращает тело ответа в сущности. Исключение из-за битых данных
наружу не выходит:

```dart
static ProjectEntity? parse(ResponseEntity data) =>
    SafeService.parse<ProjectEntity>(data, ProjectEntity.fromJson);

static List<ProjectEntity> parseList(ResponseEntity data) =>
    SafeService.parseList<ProjectEntity>(data, ProjectEntity.fromJson);
```

`parse` возвращает `null` на пустом или битом теле. `parseList` возвращает
пустой список, если тело не список, а элемент, который не разобрался,
пропускает: одна плохая запись не роняет всю страницу. Каждый сбой пишется
в лог.

Репозиторий читает тело только у ответа, который пришёл и успешен. Эту
проверку делает `ResponseEntityParsing` на `ResponseEntity?`:

```dart
Future<ProjectEntity?> project(int id) async {
  final ResponseEntity? response = await getIt<RequestService>().send(
    RequestGet(path: 'projects/$id'),
  );
  return response.parsedOrNull(ProjectEntity.parse);
}
```

`parsedOrNull` возвращает `null` и ничего не разбирает, если ответа нет или
его статус не 2xx. `isOkOrFalse` подходит для запроса, тело которого никто не
читает: отправка кода, выход из аккаунта.

В лог попадают и все запросы с ответами: метод, путь и статус. Тела пишутся
только пока включён `canLogSensitiveData` (по умолчанию только в
debug-сборках).

## Онлайн и офлайн

Есть ли у приложения связь, решается по двум источникам: по сетевому
интерфейсу (`connectivity_plus`) и по самому бэкенду. Связь, о которой
сообщает система, ещё ничего не гарантирует: бывает Wi-Fi без интернета,
captive portal или упавший бэкенд. Поэтому последнее слово за бэкендом:
офлайн-режим включается, когда запросы перестают до него доходить, и
выключается, когда какой-то запрос снова проходит.

### Сетевой сервис

Приложение один раз наследует `NetworkServiceBase` и задаёт в нём, как
пинговать бэкенд. Этот же класс — единственное место, которое реагирует на
события всех запросов:

```dart
@lazySingleton
final class NetworkService extends NetworkServiceBase {
  @visibleForTesting
  NetworkService();

  @override
  Future<bool> sendPingRequest() async {
    final ResponseEntity? response = await getIt<RequestService>().send(
      RequestGet(
        path: 'ping',
        silence: true,
        durationType: RequestDurationType.short,
      ),
    );
    return response != null;
  }

  @override
  void onUpdate(NetworkEvent event) {
    super.onUpdate(event);

    if (event is NetworkUnauthorized) unawaited(signOut());
  }

  @disposeMethod
  @override
  void dispose() => super.dispose();
}
```

Вызовите `prepare()` один раз на старте, когда сервис запросов готов. Он
подписывается на `NetworkSubject`, начинает следить за интерфейсом и один раз
пингует бэкенд. Дальше сервис живёт так:

* **Офлайн** включается, когда пинг подтверждает потерю связи.
  `NetworkConnectionLost` — только сигнал. Его источники: интерфейс сообщил,
  что связи нет; запрос не дошёл до бэкенда (таймаут, нет сокета, ошибка SSL,
  `504`). Сервис ждёт `lossConfirmationDelay` (по умолчанию 1 с,
  переопределите геттер) и пингует бэкенд. Офлайн включает только неудачный
  пинг. Все потери, пришедшие за это время, ждут того же пинга, а прошедший
  запрос их отменяет. Неудачный пинг на старте включает офлайн сразу. Тогда
  всем слушателям уходит `NetworkOffline`.
* **Потерю связи по интерфейсу** сервис через 3 с читает заново и только
  потом сообщает о ней. iOS сразу после переподключения ненадолго сообщает,
  что связи нет. Android после возврата из фона тоже говорит «нет сети», пока
  не снимет с приложения блокировку.
* **В офлайне** сервис пингует бэкенд каждые `pingPeriod` (по умолчанию 30 с,
  переопределите геттер) и сразу, как только интерфейс снова сообщает о
  связи.
* **Онлайн** возвращается с первым успешным пингом или с любым запросом,
  получившим ожидаемый ответ. Тогда всем слушателям уходит `NetworkRestore`.
  Тихий запрос (`silence`) ни о чём не сообщает, поэтому не считается.

Опросы и всё подобное останавливайте по `NetworkOffline`, а не по
`NetworkConnectionLost`. Неподтверждённая потеря никогда не заканчивается
событием `NetworkRestore`, и остановленное по ней так и осталось бы стоять.

Состояние для UI (плашка офлайна, недоступные действия) даёт
`isOnlineNotifier` (`ValueNotifier<bool>`), рядом с ним геттеры `isOnline` и
`isOffline`. `isWiFi` нужен для настроек вроде «скачивать только по Wi-Fi».

Владелец, который держит подписки, а не слушателей (например, view model,
отменяющая всё в `dispose`), подписывается через `listen`. Он вызывается по
разу на каждое переключение:

```dart
_subscription = networkService.listen(
  ({required isOnline}) => isOnline ? resume() : pause(),
);
```

`LifecycleService` перечитывает интерфейс каждый раз, когда приложение
возвращается на передний план: начиная с Android 8.0 фоновое приложение не
получает изменений связи.

### Перезагрузка после восстановления связи

Экран, данные которого не загрузились в офлайне, перезагружает их после
восстановления связи через `ConnectionRestoreMixin`:

```dart
final class ProjectListVM with ConnectionRestoreMixin {
  void init() => prepareConnection();

  Future<void> dispose() => disposeConnection();

  @override
  void onConnectionRestore() => unawaited(refresh());
}
```

Оба вызова можно повторять без вреда: `prepareConnection` не создаёт вторую
подписку, а `disposeConnection` работает, даже если `prepareConnection` не
вызывался. Кому миксин не подходит, слушает `NetworkSubject` напрямую:
`listen` для всех событий, `listenConnectionRestore` только для
восстановления связи.

## Жизненный цикл приложения

Смену состояний `AppLifecycleState` раздаёт синглтон `LifecycleService`.
Подпишитесь на неё:

```dart
  /// Create onUpdate function
  void onUpdate(AppLifecycleState state){
    /// Do some stuff
  }

  /// And subscribe to changes
  getIt<LifecycleService>().listen(onUpdate);
```

## Сервис локального хранилища

Синглтон, зарегистрированный в getIt, на основе
[flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage)
и [hive_ce](https://pub.dev/packages/hive_ce).

Добавьте зависимости в `pubspec.yaml`:

```yaml
dependencies:
  ...
  hive_ce: 2.20.2
  hive_ce_flutter: 2.4.0
  ...
dev_dependencies:
  ...
  hive_ce_generator: 1.11.2
  ...
```

`hive_ce_generator` 1.11.2 пока ограничивает `analyzer` версией `^12.0.0`, а
этот пакет требует `^13.0.0`. Пока генератор не догонит, приложение разрешает
эту пару через `dependency_overrides` для `analyzer`. Генераторы работают
только при сборке, так что сгенерированный код достаточно один раз проверить.

Сгенерируйте все адаптеры (подробнее
[здесь](https://pub.dev/packages/hive_ce#store-objects)) и подготовьте
**StorageService**:

```dart
await getIt<StorageService>().prepare(
  cipherKey: 'secret key',
  registerAdapters: hive.registerAdapters, // Generated by Hive CE Generator
);
```

Если ключ не удаётся сохранить — связка ключей заблокирована, Android
Keystore недоступен, — боксы этой сессии живут в памяти. Записанные на диск
ключом, которого не будет при следующем запуске, они стали бы там
нечитаемыми. Сбой пишется в лог, а следующий запуск снова пробует сохранить
ключ.

Бокс, который сохранённый ключ не читает, откладывается в сторону, а на его
месте открывается пустой. Так бывает, когда ключа, которым бокс записан, больше
нет: его потеряла связка ключей или Keystore, резервная копия восстановилась
без него, iOS-приложение перешло к другой команде. Генерируется новый ключ, и
старый бокс больше не откроется — без этого шага `open` бросает, и запуск
останавливается. Файл не удаляется, а переименовывается в
`<box>.hive.unreadable-<миллисекунды>` рядом с боксами, так что данные целы,
если старый ключ вернётся. Шаг пишется в лог ошибкой. Любой другой сбой `open`
пробрасывается: адаптер, которого нет в сборке, — это ошибка в коде, и она не
должна стоить пользователю бокса. Нужен hive_ce 2.20.1 или новее — ниже Hive
сам обрезает такой бокс до нуля. В вебе переименовывать нечего, и ошибка
пробрасывается.

## Открытие ссылок

Статические хелперы на основе
[url_launcher](https://pub.dev/packages/url_launcher): открыть ссылку,
отправить письмо. Каждый возвращает, удалось ли действие:

```dart
final bool linkResult = await UrlLauncher.launchLink('https://link');
final bool emailResult = await UrlLauncher.sendEmail(
      to: 'smth@email.com',
      title: 'Awesome email',
      body: 'Strong email body!',
    );
```

`makeCall` и `sendSms` открывают приложения телефона и сообщений. В вебе
`launchLinkInSameTab` и `launchLinkViaLocation` открывают ссылку в текущей
вкладке браузера, а не в новой.

`downloadLink` скачивает файл по ссылке, а не открывает его. В вебе это
работает только для ссылок с домена самой страницы. Ссылка на другой домен
откроется в новой вкладке, если её сервер не отдаёт
`Content-Disposition: attachment`. Вне веба ссылка просто открывается.

Чтобы открытие ссылок из VM можно было тестировать, используйте вместо
статического `UrlLauncher` контракт `UrlLauncherPro` (`open` / `sendEmail` /
`call` / `sendSms`) с его реализацией `UrlLauncherRouter`. Его регистрирует
модуль пакета: берите его из getIt или через конструктор, как и
[NavigationServicePro](#navigationservicepro-injectable-фасад).

## Поделиться

**ShareService** на основе [share_plus](https://pub.dev/packages/share_plus)

```dart
await ShareService.share(text: text);
```

## Тактильная отдача

**HapticService** — тактильная отдача поверх `HapticFeedback` из Flutter.
Вместо голых уровней силы вибрации у него небольшой словарь смыслов:
вызывающий код говорит, что произошло, а ощущение «выбор сдвинулся», «действие
сработало» или «не вышло» одинаково во всём приложении.

```dart
final HapticService _haptic;      // constructor-injected into a view model

unawaited(_haptic.selection());   // a choice moving under the finger
unawaited(_haptic.lightImpact()); // a small action landing
unawaited(_haptic.mediumImpact());// a mode changing
unawaited(_haptic.longPress());   // a context menu picking up (iOS only)
unawaited(_haptic.success());     // a job coming good  — two rising beats
unawaited(_haptic.failure());     // something refused  — three flat beats
```

`HapticService` — контракт, и берут его через конструктор. Поэтому тест может
передать VM фейк и проверить, какие сигналы та запросила.

Как пользоваться:

* Сигнал — это отклик на то, что пользователь уже видит, а не самостоятельное
  сообщение. Привязывайте его к видимому изменению, а не к ветке кода, которая
  это изменение вызвала. Восстановление сохранённого состояния при открытии
  экрана — не жест, оставьте его без отклика.
* Своя настройка «вибрация вкл / выкл» приложению не нужна: обе мобильные
  платформы учитывают собственный переключатель тактильной отдачи.
* `longPress()` работает только на iOS, и это намеренно. На Android
  ink-эффект Material уже сам запускает платформенный отклик долгого нажатия,
  и второй поверх него даёт двойной.

Платформа без канала тактильной отдачи (десктоп, веб) запоминается после
первого отказа и больше не опрашивается. Иначе такой частый сигнал, как
`selection()`, писал бы строку в лог на каждый шаг перетаскивания.

## Буфер обмена

**ClipboardService** — системный буфер обмена. Каждое копирование
сопровождается тактильным сигналом: у скопированного текста нет визуального
отклика, поэтому нажатие должно хотя бы ощущаться.

```dart
await ClipboardService.set('text to copy');
final String text = await ClipboardService.get();
```

## Страница в магазине приложений

**StoreService** — открывает страницу приложения в магазине. Это одно место
на любой повод отправить туда пользователя: оценить приложение, поставить
обновление, которого теперь требует бэкенд. Страница одна и та же.
Идентификатор приложения в App Store задаётся один раз при старте, так что
самому нажатию ничего передавать не нужно:

```dart
getIt<StoreService>().appStoreId = '1234567890'; // Apple platforms only

// the control is shown only where there is a store to open
if (getIt<StoreService>().isAvailable) ...

await getIt<StoreService>().openListing();
```

Магазин, который плагин умеет открыть, есть на Android, iOS и macOS. На
остальных платформах `isAvailable` равно `false`, а `openListing()` ничего не
делает: приложение скрывает элемент управления, а не показывает тот, что
никуда не ведёт. На платформах Apple страницу не найти без `appStoreId`. Если
его нет, в лог пишется ошибка, исключение не выбрасывается.

Встроенное окно оценки (in-app review) намеренно не используется. Система
показывает его по своему усмотрению, а если пользователь уже оценил приложение
или квота платформы исчерпана, не показывает вообще. При этом `isAvailable()`
плагина продолжает отвечать `true`, и приложение не может отличить показанное
окно от проглоченного. Кнопка «Оцените нас» должна каждый раз куда-то вести, а
это гарантирует только страница в магазине.

## Идентификаторы

**UuidPro** — случайные идентификаторы (v4) для записей, которые приложение
хранит локально:

```dart
final String uid = UuidPro.get();
```

Генератор один на всё приложение: у `Uuid` внутри собственный генератор
случайных чисел, и создавать новый на каждый идентификатор расточительно.

## Локаль приложения

**ApplicationLocale** — заставляет `intl` форматировать даты и числа на языке
интерфейса. Оберните им корневое приложение в `MaterialApp.builder`:

```dart
MaterialApp.router(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, child) => ApplicationLocale(child: child!),
  // ...
)
```

После этого форматтеру не нужен аргумент локали:

```dart
DateFormat('d MMMM').format(date); // «5 марта» in a Russian application
NumberFormat.decimalPattern().format(1.5); // «1,5»
```

Зачем это нужно. Без него `DateFormat` и `NumberFormat` берут локаль
устройства, а не приложения. Приложение только на русском на телефоне с
английским языком показывает текст по-русски, а месяцы, дни недели и
десятичные разделители по-английски. Обычная заплатка, локаль в каждом вызове
форматтера вроде `DateFormat('d MMMM', 'ru')`, прячет баг, и её приходится
переделывать с каждым добавленным языком.

Виджет берёт локаль, на которой нарисован интерфейс, из `Localizations`.
Что бы её ни выбрало — системные языки, `MaterialApp.locale` с языком из
настроек приложения, колбэк выбора локали, — `intl` получает ту же. Она
меняется вместе с текстом: когда новые переводы загрузились и до того, как
перестроятся виджеты ниже, и каждая смена логируется.

Что нужно знать:

* Это больше не `localeListResolutionCallback` (0.5.0). Flutter вызывает этот
  колбэк и для системных языков, и для `MaterialApp.locale`, поэтому он не
  может отличить язык, выбранный в приложении, от системного. При заданной
  `MaterialApp.locale` смена системных языков отдавала `intl` системный язык,
  хотя интерфейс оставался на выбранном.
* Не задавайте `Intl.systemLocale` (`findSystemLocale()`) «для правильного
  форматирования». Именно из-за него форматтеры говорят на языке устройства.
  После того как виджет отработал, `intl` к нему больше не обращается.
* `DateFormat` нужны символы дат для локали. Их загружают делегаты
  `flutter_localizations`, и `AppLocalizations.localizationsDelegates` их уже
  включает. Приложение без них вызывает `initializeDateFormatting()` само.
* Виджет-тест строит собственный `MaterialApp`. Тест, который проверяет
  отформатированные даты или числа, оборачивает его тем же виджетом или
  задаёт `Intl.defaultLocale` в `setUp`. Иначе он форматирует в `en_US`.

## Фото в HEIC

**HeifConverter** превращает фото в HEIC / HEIF в JPEG. Вызывайте его сразу
после того, как выбор файла вернул результат, до превью и загрузки:

```dart
final XFile? picked = await ImagePicker().pickImage(
  source: ImageSource.gallery,
);
if (picked == null) return;

final XFile? file = await HeifConverter.convertIfHeif(picked);
if (file == null) {
  // A HEIF photo this device cannot convert: show "format not supported"
  return;
}

// The same file goes to the preview and to the upload
```

Что возвращается:

* сам выбранный файл, если это не HEIF: JPEG, PNG, видео, PDF;
* JPEG с именем исходного файла (`IMG_0042.HEIC` → `IMG_0042.jpg`), если HEIF;
* `null`, если фото в HEIF преобразовать не удалось. Причина пишется в лог.

Длинная сторона преобразованного фото ограничена 4096 px (`maxDimension`),
качество JPEG — 90 (`quality`).

Зачем это нужно. HEIC — формат камеры iPhone по умолчанию. Браузеры, кроме
Safari, его не показывают, и выбранное фото остаётся пустым местом в превью.
Многие бэкенды принимают только JPEG и PNG. Преобразованное фото везде одно и
то же: в превью, на сервере и на экране получателя.

Как это устроено:

* Формат определяется по первым байтам файла, а не по имени.
* На Android, iOS и macOS фото декодируют системные кодеки, а JPEG кодируется
  в фоновом изоляте. На Android 8 и более ранних, а также на Linux декодера
  HEIF нет, и ответ там — `null`.
* В вебе фото сначала декодирует браузер. Safari это умеет, а на iOS все
  браузеры работают на движке Safari. Chrome и Firefox не умеют, и тогда пакет
  загружает из своих ассетов heic-to — libheif, собранную в JavaScript. Канвас
  уменьшает кадр и кодирует JPEG.

В вебе:

* heic-to весит 3 МБ. Страница загружает её один раз, на первом фото, которое
  браузер не декодировал сам. Страница, которой она не понадобилась, её не
  загружает. На другие платформы она не попадает: ассет объявлен с
  `platforms: [web]`.
* Странице с Content Security Policy нужно разрешить модуль со своего домена
  (`script-src 'self'`) и воркер с адреса `blob:` (`worker-src blob:`):
  heic-to декодирует в воркере. Ни `unsafe-eval`, ни `wasm-unsafe-eval` не
  нужны.
* heic-to и libheif распространяются под LGPL-3.0. Текст лицензии лежит рядом
  со скриптом, в `assets/heic_to/LICENSE`.

Чтобы обновить heic-to, возьмите `dist/csp/heic-to.js` и `LICENSE` из
npm-пакета `heic-to`, положите их в `assets/heic_to/` и поменяйте версию в
комментарии `heif_to_jpeg_web.dart`.

## Виджеты

```dart
BannerPro(application: application),
```

`BannerPro` помечает непродакшн-сборку угловой лентой с [именем](#флейвор)
флейвора. Он оборачивает всё приложение, над всеми маршрутами, чтобы ни один
экран не мог его перекрыть. На `FlavorProduction` возвращает дочерний виджет
как есть.

```dart
EmptyButton(
  onClick: onClick,
  child: child,
),
```

`EmptyButton` — область нажатия без визуального отклика. Единственное, что он
рисует, это рамка фокуса при фокусе с клавиатуры
(`FocusHighlightMode.traditional`): с прозрачным оверлеем пользователь
клавиатуры иначе не видел бы, где находится. Передайте `focusBorderRadius`,
чтобы повторить скругление дочернего виджета.

```dart
UnfocusingTap(child: child),
```

`UnfocusingTap` снимает фокус с поля ввода по тапу мимо него.

```dart
OpacityPro(
  isFullyOpaque: isEnabled,
  minOpacity: 0,
  child: child,
),
```

`OpacityPro` анимирует `child` между полной непрозрачностью и `minOpacity`.

```dart
EnabledPro(
  isEnabled: isAvailable,
  disabledOpacity: 0,
  child: child,
),
```

`EnabledPro`, пока `isEnabled` равно `false`, гасит `child` до
`disabledOpacity` и не пропускает к нему нажатия.

```dart
ExpansionTilePro(
  title: title,
  titleStyle: titleStyle,
  icon: chevron,
  isExpanded: isExpanded,
  onToggle: onToggle,
  highlightColor: highlightColor,
  borderRadius: borderRadius,
  duration: duration,
  child: child,
),
```

`ExpansionTilePro` — раскрывающаяся строка списка: заголовок с шевроном
(`icon`, в раскрытом состоянии повёрнут на пол-оборота) и `child` под ним.
Состояние раскрытия хранит вызывающий код (`isExpanded` + `onToggle`): один
список держит открытой одну строку, другой сколько угодно. Всё визуальное
задаётся параметрами, своей дизайн-системы у строки нет. Область нажатия —
`EmptyButton`: никакого ripple, только рамка фокуса с клавиатуры.

Подсветка при наведении выходит за строку по горизонтали на `highlightBleed`
(по умолчанию 12), чтобы заголовок остался на одной вертикали с остальным
блоком. Отсюда два требования: ни один предок не должен обрезать эти края
(списку нужен `clipBehavior: Clip.none`), а там, где снаружи места нет (в
модальном окне, в колонке вплотную к краю), дайте строке отступ той же ширины.

### Адаптивные раскладки и прокрутка

`LayoutClassScope<T>` передаёт класс раскладки виджетам. Рассчитайте класс
по ширине окна и платформе в приложении и передайте его из билдера
приложения. `LayoutSwitcher` проверяет переданное приложением правило
`isWide` и строит нужное тело экрана. Размещайте переключатель под владельцем
состояния экрана, чтобы при изменении размеров окна сохранить загруженные данные.

`SlottedScrollView` применяет отступы к основному sliver и размещает шапку
и футер на всю ширину. `SliverFooter` можно использовать и в собственном
поле прокрутки. Для вложенного списка задайте `primary: false`. При
необходимости передайте физику прокрутки приложения.

`SliverAlignedRows` лениво строит сетку в вертикальной области прокрутки.
Число колонок зависит от ширины, оставшейся после отступов и боковых панелей.
Ширина ячеек одинаковая, а высота ряда равна высоте самой высокой ячейки.
При обычной прокрутке уже созданные ряды сохраняют свои экземпляры виджетов.

`PullToRefresh` принимает обработчик обновления, порог оттяжки и билдер
индикатора. Поддерживает фильтр уведомлений о прокрутке и подвижный край
индикатора. Передайте `onArmed`, если у порога нужна тактильная отдача.

`RouteLeaveListener` следит за страницей `auto_route`, пока она в дереве.
Это позволяет, например, сохранить правку при смене вкладки или открытии
другой страницы поверх неё. Диалог поверх страницы сохраняет иерархию маршрутов.

## Шторки

Прокручиваемая шторка закрывается так же, как короткая: когда список стоит в
самом верху, свайп вниз тянет саму шторку, а не оттягивает список.
Прокрученный список сначала доезжает до верха, а остаток того же свайпа
двигает шторку. Свайп обратно вверх сначала возвращает шторку, потом
прокручивает список.

Модальная шторка показывается через `ModalSheetOverdrag.show`, параметры —
как у `showModalBottomSheet`:

```dart
ModalSheetOverdrag.show<T>(
  context: context,
  isScrollControlled: true,
  builder: builder,
);
```

Маршрут, собранный вручную, берёт те же две части: `SheetOverdragTransition`
отдаёт маршруту `transitionAnimationController` и `sheetAnimationStyle`, а
`ModalSheetOverdrag` оборачивает содержимое. Ручки для перетаскивания нет:
с ней шторка была бы выше своего содержимого, и при свайпе за содержимое
обгоняла бы палец.

Палец ведёт тот же переход маршрута, что и свайп за шапку: вместе со шторкой
светлеет фон, шторка закрывается ниже половины своей высоты или броском, а
отпущенная раньше возвращается на место. Переход освобождает
`ModalSheetOverdrag`, когда шторка уходит с экрана: маршрут переданный ему
контроллер не освобождает.

Списку без своей физики больше ничего не нужно. Список, который задаёт физику
сам, оборачивает её:

```dart
ListView(
  physics: SheetOverdrag.physicsOf(context, const BouncingScrollPhysics()),
  children: children,
),
```

Вне шторки `physicsOf` возвращает физику как есть, поэтому общий виджет
списка может вызывать его всегда.

Шторка, которая не модальный маршрут (например, полноэкранный плеер, который
сворачивают свайпом вниз), реализует `SheetOverdragTarget`: где шторка,
сдвинуть её, отпустить. Содержимое она оборачивает в
`SheetOverdrag(target: this, child: …)`.

Почему так:

* Свайп самой шторки на её содержимом не начинается: жест забирает список.
  Поэтому часть свайпа за верхним краем перехватывается в физике списка.
* `SheetOverdrag` кладёт эту физику в `ScrollConfiguration`. Но физика,
  которую задал список, стоит раньше, а `BouncingScrollPhysics` смещение
  дальше не передаёт. Отсюда `physicsOf`. У обёрнутого так списка остаётся
  второе звено из конфигурации, и оно пропускает то, что уже забрало первое.

## Веб

Flutter в вебе — это canvas, вокруг которого клавиатура, мышь и адресная
строка. Многое из того, что страница в браузере получает бесплатно,
приходится подключать вручную. В этом разделе собрано, что для этого даёт
пакет, и правила, которым должно следовать приложение, чтобы всё работало.

### Прокрутка с клавиатуры

В вебе Flutter сам сопоставляет стрелки, PageUp/PageDown и пробел с
`ScrollIntent` и обрабатывает их встроенным `ScrollAction`. Это действие
прокручивает `Scrollable`, внутри которого находится виджет в фокусе. Если
внутри прокручиваемых областей ничего не в фокусе, оно берёт
`PrimaryScrollController` маршрута, и у того должна быть **ровно одна**
подключённая позиция прокрутки.

Здесь веб отличается от мобильных платформ. В вебе `defaultTargetPlatform`
равен ОС хоста, то есть в десктопном браузере это десктоп. А на десктопе
прокручиваемые области **не** подхватывают primary-контроллер автоматически:
у контроллера нет клиентов, и клавиши ничего не делают.

Правила, при которых прокрутка работает:

- **`primary: true` получает ровно одна корневая прокручиваемая область на
  маршрут**: список страницы, список шторки, список диалога. Вложенные списки
  (`shrinkWrap`, `NeverScrollableScrollPhysics`) не должны быть `primary`:
  вторая позиция на контроллере маршрута ломает и действие прокрутки, и
  десктопный скроллбар.
- Область, которая **владеет** контроллером маршрута (передаёт его как
  `controller` и читает из него `offset`), оборачивает своё содержимое в
  `PrimaryScrollController.none`. На мобильных платформах вложенные
  вертикальные списки наследуют primary-контроллер и без этого тоже
  подключились бы к нему.
- **Вкладки (`IndexedStack`)**. Flutter исключает скрытую вкладку из фокуса,
  но фокус при этом попадает на scope над вкладками, где прокручивать нечего.
  Когда вкладка становится активной, переведите фокус на верхний маршрут её
  навигатора через `focusTopRoute(Navigator.of(context))`. Делайте это после
  кадра: пока стек не перестроился, вкладка всё ещё исключена, и запрос молча
  отбрасывается.

  ```dart
  WidgetsBinding.instance.addPostFrameCallback(
    (_) => focusTopRoute(Navigator.of(context)),
  );
  ```

- `unfocus()` (а с ним и `UnfocusingTap`) не трогает фокус, если тот уже
  стоит на scope. Снятие фокуса со scope переносит его на scope уровнем выше,
  и тап по фону страницы иначе ломал бы прокрутку с клавиатуры.
- `TextField` в фокусе оставляет клавиши себе, как и в браузере.

`KeyboardShortcutsPro` добавляет клавиши, которые Flutter не сопоставляет:
Home/End (в том числе с Ctrl), Shift+Space и, только на платформах Apple,
сочетания, которыми браузер на macOS прокручивает страницу: Cmd+Up/Down к
краям страницы, Option+Up/Down на экран, Option+Left/Right то же по
горизонтали. Передайте обе карты в приложение. Они дополняют стандартные, так
что внутри поля по-прежнему побеждают сочетания для редактирования текста:

```dart
MaterialApp.router(
  shortcuts: KeyboardShortcutsPro.shortcuts,
  actions: KeyboardShortcutsPro.actions,
  ...
)
```

Почему так:

* Собственная Apple-карта Flutter до браузера не доходит: в вебе
  `defaultShortcuts` возвращает веб-карту, какой бы ни была ОС хоста. А там,
  где Apple-карта действует, Cmd+стрелка сдвигает всего на одну строку.
* Сочетания с Option привязаны только на платформах Apple: в других ОС это
  Alt+стрелка, а Alt+Left/Right там — «назад» и «вперёд» самого браузера.
* Cmd+Left/Right не привязан нигде: этим сочетанием любой браузер ходит по
  своей истории, а клавиша, которую приложение не обрабатывает, уходит
  браузеру.
* `actions` заменяют `ScrollAction` фреймворка на `ScrollActionPro`, и именно
  он делает пригодной **зажатую** клавишу. Фреймворк анимирует каждое нажатие
  отдельным тикером, а тикер на первом кадре сообщает нулевое прошедшее
  время: при автоповторе клавиши каждый второй кадр оставлял страницу на
  месте, а следующий наверстывал рывком. `ScrollActionPro` на каждое нажатие
  сдвигает цель, а к цели страницу тянет один общий тикер: пока клавиша
  зажата, скорость ровно та, которую задают повторы, а пройденный путь всегда
  равен сумме нажатий. Home/End работают так же, целясь в неподвижную точку.
  Действие включено, только когда ему есть что прокручивать по оси intent'а,
  иначе клавишу получает следующий в цепочке. Механика тяги описана в
  doc-комментарии `ScrollActionPro`.

### Ссылки

Для браузера область нажатия — не ссылка: нет ни URL при наведении, ни
Ctrl/Cmd+клика или клика средней кнопкой в новую вкладку. `RouteLink` делает
виджет настоящей ссылкой в вебе (`Link` из `url_launcher`, элемент `<a>`
поверх виджета), а на остальных платформах остаётся обычным `EmptyButton`:

```dart
RouteLink(
  path: '/catalog/product/1', // absolute in-app path; null — no link, tap only
  onClick: viewModel.openDetails,
  child: card,
)
```

Обычный клик уходит в `onClick`: та же навигация внутри приложения, что и
раньше, со всеми данными, которые уже есть у VM. Ссылке достаётся только клик
с клавишей-модификатором: новую вкладку браузер открывает сам, а навигацию в
текущей вкладке плагин отменяет, пока приложение не вызовет `followLink`.

Внутренние маршруты передаются плагину как полные браузерные URL с учётом
стратегии адресации и базового пути. Поэтому Ctrl/Cmd+клик открывает отдельную
вкладку и при задержке жеста режимом доступности, когда браузер уже отменил
исходный клик.

Как строить `path`:

* Из того же объекта маршрута, который пушит клик
  (`RouteMatcher.matchByRoute` + `UrlState.fromSegments` из auto_route).
  Тогда URL при наведении совпадает с тем, куда ведёт клик.
* В закодированной форме (`uri.toString()`), а не раскодированный
  `UrlState.url`.
* Query держите в строке пути: виджет её разбирает сам, а `Uri(path:)`
  закодировал бы `?` через percent-encoding.

Внешний URL (`https://…`) работает так же и получает `target="_blank"`:
контекстное меню браузера распознаёт его как ссылку, а клик с модификатором
открывает его в новой вкладке. Обычный клик по-прежнему уходит в `onClick`,
так что у приложения остаётся свой способ открывать такие ссылки.

Для абзаца со ссылками или действиями внутри текста используйте `InlineText`.
Каждый элемент переносится внутри абзаца, получает одну остановку Tab и
передаёт вспомогательным технологиям полное название.
`InlineTextPart.address` поддерживает перенос по разделителям адреса.
`InlineTextPart.action` даёт действию без адреса семантику кнопки.

```dart
InlineText(
  builder: (span) => Text.rich(span, style: bodyStyle),
  parts: [
    const InlineTextPart.text('Read our '),
    InlineTextPart.link(
      'privacy policy',
      url: privacyPolicyUrl,
      style: bodyStyle,
      onClick: openPrivacyPolicy,
    ),
    const InlineTextPart.text('.'),
  ],
)
```

### Автопрокрутка средней кнопкой мыши

Браузер умеет прокручивать страницу по клику средней кнопкой: нажатие ставит
якорь, затем мышь задаёт направление и скорость, а клик завершает режим. С
Flutter-приложением браузер этого сделать не может: Flutter рисует в canvas, и
в документе нет своего прокручиваемого элемента. `AutoScrollPro` воссоздаёт
этот режим поверх приложения. Оберните им приложение целиком, над
навигатором, тогда метка якоря и блокировка указателя одинаково накрывают
страницы, шторки и диалоги:

```dart
MaterialApp.router(
  builder: (_, child) => AutoScrollPro(child: child!),
  ...
)
```

Как режим устроен:

* Шаг отправляется так же, как от колеса мыши: синтезированным
  `PointerScrollEvent`, нацеленным в якорь, а не записью в позицию прокрутки.
  Тогда фреймворк сам выбирает область, в которую целился пользователь,
  сохраняет её физику и передаёт движение родителю, когда вложенному списку
  дальше ехать некуда. Лишь когда под якорем вообще ничего не прокручивается
  (фиксированная шапка, боковое меню), шаг напрямую принимает primary-позиция
  маршрута. Это та же позиция, которую прокручивает клавиатура, так что
  правило *одна корневая область на маршрут* выше действует и здесь.
* Пока режим включён, указатель заблокирован: клик, завершающий режим, ничего
  не нажимает и ни на что не наводится, как и в браузере. Блокировка
  пропускает только собственные события колеса этого режима.
* Действия средней кнопки по умолчанию у браузера тоже подавлены, пока режим
  включён. Иначе клик, завершающий режим, заодно открыл бы ссылку под курсором
  в новой вкладке, ведь `RouteLink` — настоящий элемент `<a>`. Подавление
  длится до конца клика, начавшегося в режиме; порядок событий браузера описан
  в комментариях `middle_button_default_web.dart`.
* Завершить режим может только пользователь: колесом, Escape, кликом или
  отпусканием кнопки, которую тянули, а не кликнули. Уход курсора за окно и
  потеря окном фокуса режим не выключают: цель просто перестаёт обновляться, и
  страница движется так, как была нацелена в последний раз. Так же ведёт себя
  и собственный режим браузера.
* Над `RouteLink` средняя кнопка принадлежит браузеру (открывает ссылку в
  новой вкладке), поэтому ссылка забирает этот клик у режима через
  `AutoScrollScope`. Так же должно поступать всё остальное, что само отвечает
  на среднюю кнопку.

Режим не ограничен вебом: на платформе без средней кнопки он просто никогда
не запустится, а в Windows тот же жест — привычная десктопная конвенция.

### Контекстное меню браузера

Над canvas меню браузера предлагает только «Назад» и «Обновить», зато над
`RouteLink` это нативное меню ссылки: «Открыть в новой вкладке», «Копировать
адрес ссылки». Поэтому его стоит оставить. Если оно всё же мешает,
`BrowserContextMenu.disableContextMenu()` (после инициализации binding)
убирает его сразу везде, и текстовые поля показывают вместо него собственное
меню Flutter.

Если своё меню нужно только отдельным элементам (чату в списке, сообщению в
ленте), оберните каждый из них в `ContextMenuRegion`. Правый клик внутри зоны
открывает меню приложения. Меню браузера подавлено, только пока курсор над
зоной. В остальных местах поля ввода, выделение текста и ссылки сохраняют
меню браузера.

```dart
ContextMenuRegion(
  onMenu: viewModel.isMenuAvailable ? openMenu : null, // null — правая кнопка остаётся браузеру
  child: row,
)
```

Меню, показанное поверх затемнения, уводит курсор из зоны, и зона снимает
своё подавление. Показывайте такое меню через
`BrowserContextMenuService.hold`. Тогда правый клик по самому меню не вызовет
меню браузера:

```dart
await BrowserContextMenuService.hold(
  () => showGeneralDialog<void>(context: context, pageBuilder: ...),
);
```

Вне веба зона только добавляет вызов меню правой кнопкой, а сервис ничего не
делает.

Почему так:

* Выключить меню браузера для отдельного элемента нельзя: у движка один флаг
  на всё приложение. Зона поднимает его при наведении и опускает, когда курсор
  уходит. Вызов доходит до движка в том же такте, что и наведение.
* У флага несколько владельцев: зона под курсором и открытое меню. Поэтому
  сервис их считает, и вернуть меню может только последний. `suppress` и
  `release` открыты для владельцев другого рода. Каждому `suppress` нужен свой
  `release`, лишний `release` пишется в лог.
* Зона снимает подавление и при удалении, и когда у неё пропадает меню. Для
  виджета, пропавшего из-под курсора, фреймворк не присылает `onExit`, и меню
  браузера осталось бы выключенным до перезагрузки страницы.
* Средняя кнопка и клик с модификатором через контекстное меню не идут.
  Поэтому `RouteLink` внутри зоны по-прежнему открывается в новой вкладке.
  Теряется только пункт «Открыть в новой вкладке» из меню браузера.

### Фокус клавиатуры

`EmptyButton` рисует рамку фокуса при фокусе с клавиатуры, чтобы пользователь
клавиатуры видел, где находится. Кнопки Material показывают собственный
оверлей фокуса.

`PageFocusKeeper` возвращает приложению фокус, который браузер оставил на
body документа. Оберните им приложение поверх всего остального, рядом с
`AutoScrollPro`:

```dart
MaterialApp.router(
  builder: (_, child) => PageFocusKeeper(child: AutoScrollPro(child: child!)),
  ...
)
```

Откуда берётся проблема. `RouteLink` — настоящий элемент `<a>`, и браузер
оставляет свой фокус на элементе, по которому кликнули. Потом этот элемент
исчезает: карточка осталась на странице, с которой клик увёл, или ленивый
список её переиспользовал. Браузер сбрасывает фокус на body документа, за
пределы Flutter view, а Flutter паркует свой фокус на корневом scope, где ни
один виджет не принимает клавиши. Прокрутка страницы, Escape и все остальные
сочетания перестают работать до следующего клика.

`PageFocusKeeper` отличает этот случай от ухода пользователя в адресную
строку или на другую вкладку (документ по-прежнему в фокусе, но фокус у его
body) и проводит фокус вниз по цепочке последних сфокусированных узлов до
верхнего маршрута. Ровно так сделал бы следующий клик.

### Вкладка браузера

`BrowserTab` отвечает за вкладку, в которой работает веб-сборка. Вне веба он
ничего не делает, поэтому проверять платформу перед вызовом не нужно.

Используйте `BrowserActivity.isVisible`, `BrowserActivity.hasFocus` и
`BrowserActivity.changes`, чтобы реагировать на видимость и фокус. Документ
может стать видимым раньше, чем получит фокус. Читайте нужный геттер при
событии потока и отменяйте подписку при уничтожении её владельца.

`WebTextFocusRestorer` оборачивает навигатор и возобновляет ввод, когда
документ браузера снова получает фокус. Его можно разместить внутри
`PageFocusKeeper` в билдере приложения, чтобы сохранить работу клавиатуры
на странице и в активном поле.

`BrowserTab.reload()` перезагружает страницу, как кнопка браузера. Это способ
пересобрать то, что приложение не может заменить на ходу: экраны, построенные
под сессию, которую сменила другая вкладка, или данные, не загрузившиеся без
сети.

Метка — короткая строка, общая для всех вкладок сайта. Одна вкладка её
записывает, остальные узнают об изменении:

```dart
BrowserTab.watchMarker('app.session', () {
  final String? marker = BrowserTab.readMarker('app.session');
  if (marker == knownMarker) return;
  ... // в другой вкладке вошли или вышли
});

BrowserTab.writeMarker('app.session', '$userId:$signInTime');
```

Почему так:

* Метка хранится в `localStorage`: об изменениях там браузер сам сообщает
  остальным вкладкам сайта. IndexedDB, где Hive держит свои боксы, такого
  события не присылает.
* Вкладка, записавшая метку, собственную запись не слышит.
* Колбэк срабатывает и тогда, когда вкладка снова становится видимой.
  Замороженная в фоне вкладка может пропустить событие, и проверка при
  возвращении закрывает эту дыру. Поэтому колбэк — повод перечитать метку, а
  не доказательство, что она изменилась.
* Если браузер запретил сайту хранить данные, метки нет: `readMarker`
  возвращает `null`, и каждая вкладка живёт сама по себе. Ошибка пишется в
  лог.
* Ключ, который уже в ходу, не меняйте. Во время выкладки вкладки старой и
  новой версии работают рядом и должны видеть одну и ту же метку.
* После hot restart веб-приложения обработчики меток прежнего запуска Dart
  заменяются. События DOM не обращаются к устаревшим объектам сессии;
  подписки текущего запуска остаются независимыми.
