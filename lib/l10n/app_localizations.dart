import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_uz.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L10n
/// returned by `L10n.of(context)`.
///
/// Applications need to include `L10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L10n.localizationsDelegates,
///   supportedLocales: L10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L10n.supportedLocales
/// property.
abstract class L10n {
  L10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L10n of(BuildContext context) {
    return Localizations.of<L10n>(context, L10n)!;
  }

  static const LocalizationsDelegate<L10n> delegate = _L10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('uz'),
    Locale('ru'),
    Locale('en'),
  ];

  /// No description provided for @name.
  ///
  /// In ru, this message translates to:
  /// **'Имя'**
  String get name;

  /// No description provided for @permissionLocation.
  ///
  /// In ru, this message translates to:
  /// **'Установите свое местоположение'**
  String get permissionLocation;

  /// No description provided for @next.
  ///
  /// In ru, this message translates to:
  /// **'Следующий'**
  String get next;

  /// No description provided for @travelHistory.
  ///
  /// In ru, this message translates to:
  /// **'История поездок'**
  String get travelHistory;

  /// No description provided for @paymentMethod.
  ///
  /// In ru, this message translates to:
  /// **'Способ оплаты'**
  String get paymentMethod;

  /// No description provided for @promocod.
  ///
  /// In ru, this message translates to:
  /// **'Промокод'**
  String get promocod;

  /// No description provided for @support.
  ///
  /// In ru, this message translates to:
  /// **'Поддержка'**
  String get support;

  /// No description provided for @logOut.
  ///
  /// In ru, this message translates to:
  /// **'Выйти'**
  String get logOut;

  /// No description provided for @dostup.
  ///
  /// In ru, this message translates to:
  /// **'Включите общий доступ к местоположению, чтобы ваш водитель мог видеть, где вы находитесь'**
  String get dostup;

  /// No description provided for @goToHome.
  ///
  /// In ru, this message translates to:
  /// **'На главную страницу'**
  String get goToHome;

  /// No description provided for @email.
  ///
  /// In ru, this message translates to:
  /// **'Электронная почта'**
  String get email;

  /// No description provided for @parol.
  ///
  /// In ru, this message translates to:
  /// **'Пароль'**
  String get parol;

  /// No description provided for @register.
  ///
  /// In ru, this message translates to:
  /// **'Регистрация'**
  String get register;

  /// No description provided for @signUp.
  ///
  /// In ru, this message translates to:
  /// **'Зарегистрироваться'**
  String get signUp;

  /// No description provided for @requiredInput.
  ///
  /// In ru, this message translates to:
  /// **'Пожалуйста, заполните все поля'**
  String get requiredInput;

  /// No description provided for @signUp2.
  ///
  /// In ru, this message translates to:
  /// **'Войти'**
  String get signUp2;

  /// No description provided for @phoneNumber.
  ///
  /// In ru, this message translates to:
  /// **'Номер телефона'**
  String get phoneNumber;

  /// No description provided for @signIn.
  ///
  /// In ru, this message translates to:
  /// **'Вход'**
  String get signIn;

  /// No description provided for @callTaxi.
  ///
  /// In ru, this message translates to:
  /// **'Вызвать такси'**
  String get callTaxi;

  /// No description provided for @driverArrived.
  ///
  /// In ru, this message translates to:
  /// **'Я прибыл'**
  String get driverArrived;

  /// No description provided for @arrival.
  ///
  /// In ru, this message translates to:
  /// **'Прибытие'**
  String get arrival;

  /// No description provided for @writeDriver.
  ///
  /// In ru, this message translates to:
  /// **'Написать водителю'**
  String get writeDriver;

  /// No description provided for @startWiriting.
  ///
  /// In ru, this message translates to:
  /// **'Начните писать...'**
  String get startWiriting;

  /// No description provided for @noMessage.
  ///
  /// In ru, this message translates to:
  /// **'Нет сообщений'**
  String get noMessage;

  /// No description provided for @selectAdress.
  ///
  /// In ru, this message translates to:
  /// **'Выберите адрес'**
  String get selectAdress;

  /// No description provided for @selectTaxi.
  ///
  /// In ru, this message translates to:
  /// **'Выбор такси'**
  String get selectTaxi;

  /// No description provided for @standart.
  ///
  /// In ru, this message translates to:
  /// **'Стандарт'**
  String get standart;

  /// No description provided for @lux.
  ///
  /// In ru, this message translates to:
  /// **'Люкс'**
  String get lux;

  /// No description provided for @childrens.
  ///
  /// In ru, this message translates to:
  /// **'Детское'**
  String get childrens;

  /// No description provided for @electroCar.
  ///
  /// In ru, this message translates to:
  /// **'Электромобиль'**
  String get electroCar;

  /// No description provided for @travelTime.
  ///
  /// In ru, this message translates to:
  /// **'Примерное время в пути'**
  String get travelTime;

  /// No description provided for @orderTaxi.
  ///
  /// In ru, this message translates to:
  /// **'Заказать такси'**
  String get orderTaxi;

  /// No description provided for @payment.
  ///
  /// In ru, this message translates to:
  /// **'Оплата'**
  String get payment;

  /// No description provided for @paymentMetod.
  ///
  /// In ru, this message translates to:
  /// **'Способ оплаты'**
  String get paymentMetod;

  /// No description provided for @searchTaxi.
  ///
  /// In ru, this message translates to:
  /// **'Поиск такси'**
  String get searchTaxi;

  /// No description provided for @minuter.
  ///
  /// In ru, this message translates to:
  /// **'мин'**
  String get minuter;

  /// No description provided for @hour.
  ///
  /// In ru, this message translates to:
  /// **'час'**
  String get hour;

  /// No description provided for @waitingTaxi.
  ///
  /// In ru, this message translates to:
  /// **'Такси ожидает вас'**
  String get waitingTaxi;

  /// No description provided for @tripUnderway.
  ///
  /// In ru, this message translates to:
  /// **'Идет поездка'**
  String get tripUnderway;

  /// No description provided for @tippingDriver.
  ///
  /// In ru, this message translates to:
  /// **'Чаевые водителю'**
  String get tippingDriver;

  /// No description provided for @tippingBonus.
  ///
  /// In ru, this message translates to:
  /// **'Чаевые приветствуются, но не обязательны'**
  String get tippingBonus;

  /// No description provided for @leaveTip.
  ///
  /// In ru, this message translates to:
  /// **'Оставить чаевые'**
  String get leaveTip;

  /// No description provided for @leaveFeedBack.
  ///
  /// In ru, this message translates to:
  /// **'Оставить отзыв'**
  String get leaveFeedBack;

  /// No description provided for @tripOver.
  ///
  /// In ru, this message translates to:
  /// **'Поездка закончена'**
  String get tripOver;

  /// No description provided for @ready.
  ///
  /// In ru, this message translates to:
  /// **'Готово'**
  String get ready;

  /// No description provided for @userNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Несуществующий пользователь'**
  String get userNotFound;

  /// No description provided for @goToSignIn.
  ///
  /// In ru, this message translates to:
  /// **'Вы не зарегистрированы. Вам необходимо зарегистрироваться'**
  String get goToSignIn;

  /// No description provided for @error.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка'**
  String get error;

  /// No description provided for @errorInfo.
  ///
  /// In ru, this message translates to:
  /// **'Произошла ошибка, попробуйте еще раз.'**
  String get errorInfo;

  /// No description provided for @code.
  ///
  /// In ru, this message translates to:
  /// **'Код был отправлен на SMS'**
  String get code;

  /// No description provided for @signUpInfo.
  ///
  /// In ru, this message translates to:
  /// **'Или войдите с помощью'**
  String get signUpInfo;

  /// No description provided for @accaount.
  ///
  /// In ru, this message translates to:
  /// **'Нет учетной записи? '**
  String get accaount;

  /// No description provided for @verifyCode.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердить код'**
  String get verifyCode;

  /// No description provided for @resendCode.
  ///
  /// In ru, this message translates to:
  /// **'Повторить отправку'**
  String get resendCode;

  /// No description provided for @sendCode.
  ///
  /// In ru, this message translates to:
  /// **'Отправить код'**
  String get sendCode;

  /// No description provided for @didNotReceive.
  ///
  /// In ru, this message translates to:
  /// **'СМС с кодом не пришло?'**
  String get didNotReceive;

  /// No description provided for @input.
  ///
  /// In ru, this message translates to:
  /// **'Введите код'**
  String get input;

  /// No description provided for @haveAccount.
  ///
  /// In ru, this message translates to:
  /// **'Уже есть учетная запись? '**
  String get haveAccount;

  /// No description provided for @notificationPermission.
  ///
  /// In ru, this message translates to:
  /// **'Для получения сообщений'**
  String get notificationPermission;

  /// No description provided for @notification.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления'**
  String get notification;

  /// No description provided for @location.
  ///
  /// In ru, this message translates to:
  /// **'Место назначения'**
  String get location;

  /// No description provided for @loading.
  ///
  /// In ru, this message translates to:
  /// **'Загрузка'**
  String get loading;

  /// No description provided for @further.
  ///
  /// In ru, this message translates to:
  /// **'Дальше'**
  String get further;

  /// No description provided for @recent.
  ///
  /// In ru, this message translates to:
  /// **'Недавние'**
  String get recent;

  /// No description provided for @destination.
  ///
  /// In ru, this message translates to:
  /// **'Пункт назначения'**
  String get destination;

  /// No description provided for @cancelSearch.
  ///
  /// In ru, this message translates to:
  /// **'Отменить поиск'**
  String get cancelSearch;

  /// No description provided for @arriving.
  ///
  /// In ru, this message translates to:
  /// **'Прибытие'**
  String get arriving;

  /// No description provided for @goingOut.
  ///
  /// In ru, this message translates to:
  /// **'Выхожу'**
  String get goingOut;

  /// No description provided for @call.
  ///
  /// In ru, this message translates to:
  /// **'Позвонить'**
  String get call;

  /// No description provided for @emptySearchResultTaxi.
  ///
  /// In ru, this message translates to:
  /// **'К сожалению, в этом районе нет свободных такси'**
  String get emptySearchResultTaxi;

  /// No description provided for @repaetSearch.
  ///
  /// In ru, this message translates to:
  /// **'Повторить поиск'**
  String get repaetSearch;

  /// No description provided for @loadingPayment.
  ///
  /// In ru, this message translates to:
  /// **'Повторная попытка оплаты. Это может занять несколько секунд...'**
  String get loadingPayment;

  /// No description provided for @orderAmount.
  ///
  /// In ru, this message translates to:
  /// **'У вас неоплаченный заказ. Сумма заказа'**
  String get orderAmount;

  /// No description provided for @reasonForCollection.
  ///
  /// In ru, this message translates to:
  /// **'Пожалуйста, выберите причину отмены'**
  String get reasonForCollection;

  /// No description provided for @intoAccident.
  ///
  /// In ru, this message translates to:
  /// **'Попал в аварию'**
  String get intoAccident;

  /// No description provided for @contactDriver.
  ///
  /// In ru, this message translates to:
  /// **'Не могу связаться с водителем'**
  String get contactDriver;

  /// No description provided for @dirverIsLate.
  ///
  /// In ru, this message translates to:
  /// **'Водитель опаздывает'**
  String get dirverIsLate;

  /// No description provided for @priceNotReosanable.
  ///
  /// In ru, this message translates to:
  /// **'Цена не является разумной'**
  String get priceNotReosanable;

  /// No description provided for @invelidTravelAddress.
  ///
  /// In ru, this message translates to:
  /// **'Неверный адрес поездки'**
  String get invelidTravelAddress;

  /// No description provided for @send.
  ///
  /// In ru, this message translates to:
  /// **'Отправить'**
  String get send;

  /// No description provided for @repeatSearch.
  ///
  /// In ru, this message translates to:
  /// **'Повторить платеж'**
  String get repeatSearch;

  /// No description provided for @addToCard.
  ///
  /// In ru, this message translates to:
  /// **'Добавить карту'**
  String get addToCard;

  /// No description provided for @numberCard.
  ///
  /// In ru, this message translates to:
  /// **'Номер карты'**
  String get numberCard;

  /// No description provided for @nameCard.
  ///
  /// In ru, this message translates to:
  /// **'Владелец карты'**
  String get nameCard;

  /// No description provided for @validUntil.
  ///
  /// In ru, this message translates to:
  /// **'Действует до'**
  String get validUntil;

  /// No description provided for @codeSVV.
  ///
  /// In ru, this message translates to:
  /// **'Код CVV'**
  String get codeSVV;

  /// No description provided for @scannerCard.
  ///
  /// In ru, this message translates to:
  /// **'Сканировать карту'**
  String get scannerCard;

  /// No description provided for @faceId.
  ///
  /// In ru, this message translates to:
  /// **'Face ID'**
  String get faceId;

  /// No description provided for @scanner.
  ///
  /// In ru, this message translates to:
  /// **'Сканировать'**
  String get scanner;

  /// No description provided for @infoDriver.
  ///
  /// In ru, this message translates to:
  /// **'Информация о водителе'**
  String get infoDriver;

  /// No description provided for @userWith.
  ///
  /// In ru, this message translates to:
  /// **'Пользователь с '**
  String get userWith;

  /// No description provided for @year.
  ///
  /// In ru, this message translates to:
  /// **' года'**
  String get year;

  /// No description provided for @carClass.
  ///
  /// In ru, this message translates to:
  /// **'Класс автомобиля'**
  String get carClass;

  /// No description provided for @numberCar.
  ///
  /// In ru, this message translates to:
  /// **'Номер авто'**
  String get numberCar;

  /// No description provided for @promo.
  ///
  /// In ru, this message translates to:
  /// **'Промо'**
  String get promo;

  /// No description provided for @discount30.
  ///
  /// In ru, this message translates to:
  /// **'Скидка 30%'**
  String get discount30;

  /// No description provided for @infoDiscount30.
  ///
  /// In ru, this message translates to:
  /// **'Вы воспользовались двумя поездками со скидкой 30%'**
  String get infoDiscount30;

  /// No description provided for @addPromocod.
  ///
  /// In ru, this message translates to:
  /// **'Добавить промокод'**
  String get addPromocod;

  /// No description provided for @apply.
  ///
  /// In ru, this message translates to:
  /// **'Применить'**
  String get apply;

  /// No description provided for @faq.
  ///
  /// In ru, this message translates to:
  /// **'Часто задаваемые вопросы'**
  String get faq;

  /// No description provided for @previus.
  ///
  /// In ru, this message translates to:
  /// **'Предыдущие обращения'**
  String get previus;

  /// No description provided for @contact.
  ///
  /// In ru, this message translates to:
  /// **'Контакты'**
  String get contact;

  /// No description provided for @option.
  ///
  /// In ru, this message translates to:
  /// **'Опция'**
  String get option;

  /// No description provided for @account.
  ///
  /// In ru, this message translates to:
  /// **'Аккаунт'**
  String get account;

  /// No description provided for @unblockAccount.
  ///
  /// In ru, this message translates to:
  /// **'Разблокировать учетную запись'**
  String get unblockAccount;

  /// No description provided for @changePhoneNumber.
  ///
  /// In ru, this message translates to:
  /// **'Сменить номер телефона'**
  String get changePhoneNumber;

  /// No description provided for @confidentiality.
  ///
  /// In ru, this message translates to:
  /// **'Конфиденциальность'**
  String get confidentiality;

  /// No description provided for @paymentAcceped.
  ///
  /// In ru, this message translates to:
  /// **'Принятые способы оплаты'**
  String get paymentAcceped;

  /// No description provided for @tripRating.
  ///
  /// In ru, this message translates to:
  /// **'Оценка поездки'**
  String get tripRating;

  /// No description provided for @tripCancelTravel.
  ///
  /// In ru, this message translates to:
  /// **'Оплата за отмену поездки'**
  String get tripCancelTravel;

  /// No description provided for @paymentForDamage.
  ///
  /// In ru, this message translates to:
  /// **'Оплата за повреждение'**
  String get paymentForDamage;

  /// No description provided for @thinggsTheCar.
  ///
  /// In ru, this message translates to:
  /// **'В машине остались вещи'**
  String get thinggsTheCar;

  /// No description provided for @message.
  ///
  /// In ru, this message translates to:
  /// **'Сообщение...'**
  String get message;

  /// No description provided for @tellUs.
  ///
  /// In ru, this message translates to:
  /// **'Расскажите нам'**
  String get tellUs;

  /// No description provided for @goToAccident.
  ///
  /// In ru, this message translates to:
  /// **'Попал в аварию'**
  String get goToAccident;

  /// No description provided for @accidentData.
  ///
  /// In ru, this message translates to:
  /// **'Если вы попали в аварию, укажите данные поездки, и мы вернем вам деньги.'**
  String get accidentData;

  /// No description provided for @data.
  ///
  /// In ru, this message translates to:
  /// **'Дата'**
  String get data;

  /// No description provided for @time.
  ///
  /// In ru, this message translates to:
  /// **'Время'**
  String get time;

  /// No description provided for @acciddentScene.
  ///
  /// In ru, this message translates to:
  /// **'Место аварии'**
  String get acciddentScene;

  /// No description provided for @gotInjury.
  ///
  /// In ru, this message translates to:
  /// **'Получена травма?'**
  String get gotInjury;

  /// No description provided for @yes.
  ///
  /// In ru, this message translates to:
  /// **'Да'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In ru, this message translates to:
  /// **'Нет'**
  String get no;

  /// No description provided for @accidentInfo.
  ///
  /// In ru, this message translates to:
  /// **'Произошел несчастный случай?'**
  String get accidentInfo;

  /// No description provided for @selectOption.
  ///
  /// In ru, this message translates to:
  /// **'Выберите вариант'**
  String get selectOption;

  /// No description provided for @complainDriver.
  ///
  /// In ru, this message translates to:
  /// **'Пожаловаться на водителя'**
  String get complainDriver;

  /// No description provided for @anotherProblem.
  ///
  /// In ru, this message translates to:
  /// **'Другая проблема'**
  String get anotherProblem;

  /// No description provided for @cancelDriverOrder.
  ///
  /// In ru, this message translates to:
  /// **'Извините, ваш заказ был отменен водителем. Пожалуйста, закажите еще раз'**
  String get cancelDriverOrder;

  /// No description provided for @newSearch.
  ///
  /// In ru, this message translates to:
  /// **'Новый поиск'**
  String get newSearch;

  /// No description provided for @orderWasSuccessful.
  ///
  /// In ru, this message translates to:
  /// **'Извините, ваш заказ не удался'**
  String get orderWasSuccessful;

  /// No description provided for @orderCancelUserNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Извините, эта поездка была отменена водителем, потому что вы не явились в указанное место.'**
  String get orderCancelUserNotFound;

  /// No description provided for @appeal.
  ///
  /// In ru, this message translates to:
  /// **'Обжаловать'**
  String get appeal;

  /// No description provided for @dialogSearch.
  ///
  /// In ru, this message translates to:
  /// **'Нажмите, чтобы найти нужный пункт назначения'**
  String get dialogSearch;

  /// No description provided for @dialogTaxi.
  ///
  /// In ru, this message translates to:
  /// **'Нажмите, чтобы выбрать нужную категорию такси'**
  String get dialogTaxi;

  /// No description provided for @language.
  ///
  /// In ru, this message translates to:
  /// **'Выберите язык'**
  String get language;

  /// No description provided for @selectImage.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать изображение'**
  String get selectImage;

  /// No description provided for @loadLocation.
  ///
  /// In ru, this message translates to:
  /// **'Загрузка вашего местоположения...'**
  String get loadLocation;

  /// No description provided for @signInWithPhone.
  ///
  /// In ru, this message translates to:
  /// **'Войти с номером телефона'**
  String get signInWithPhone;

  /// No description provided for @signInWitEmail.
  ///
  /// In ru, this message translates to:
  /// **'Войти с помощью электронной почты'**
  String get signInWitEmail;

  /// No description provided for @inputPhone.
  ///
  /// In ru, this message translates to:
  /// **'Введите номер'**
  String get inputPhone;

  /// No description provided for @inputPassword.
  ///
  /// In ru, this message translates to:
  /// **'Введите пароль'**
  String get inputPassword;

  /// No description provided for @error400.
  ///
  /// In ru, this message translates to:
  /// **'Проверьте введённую вами информацию. Возможно, номер телефона или пароль неверны.'**
  String get error400;

  /// No description provided for @error401.
  ///
  /// In ru, this message translates to:
  /// **'Попробуйте ещё раз, указав правильную информацию, или зарегистрируйтесь, чтобы войти в свою учётную запись'**
  String get error401;

  /// No description provided for @error404.
  ///
  /// In ru, this message translates to:
  /// **'К сожалению, информация не найдена. Повторите попытку позже или обратитесь в службу технической поддержки'**
  String get error404;

  /// No description provided for @errorResponse.
  ///
  /// In ru, this message translates to:
  /// **'К сожалению, возникла непредвиденная проблема. Проверьте подключение к Интернету или повторите попытку позже'**
  String get errorResponse;

  /// No description provided for @forgotPassword.
  ///
  /// In ru, this message translates to:
  /// **'Забыли пароль?'**
  String get forgotPassword;

  /// No description provided for @resetPassword.
  ///
  /// In ru, this message translates to:
  /// **'Сбросить пароль'**
  String get resetPassword;

  /// No description provided for @addCard.
  ///
  /// In ru, this message translates to:
  /// **'Добавить карту'**
  String get addCard;

  /// No description provided for @userName.
  ///
  /// In ru, this message translates to:
  /// **'Имя пользователя'**
  String get userName;

  /// No description provided for @cardNumber.
  ///
  /// In ru, this message translates to:
  /// **'Номер карты'**
  String get cardNumber;

  /// No description provided for @mmYy.
  ///
  /// In ru, this message translates to:
  /// **'мм/гг'**
  String get mmYy;

  /// No description provided for @successAddCard.
  ///
  /// In ru, this message translates to:
  /// **'Карта успешно добавлена'**
  String get successAddCard;

  /// No description provided for @otp.
  ///
  /// In ru, this message translates to:
  /// **'Введите отправленный код'**
  String get otp;

  /// No description provided for @newPassword.
  ///
  /// In ru, this message translates to:
  /// **'Введите новый пароль'**
  String get newPassword;

  /// No description provided for @yourLocation.
  ///
  /// In ru, this message translates to:
  /// **'Ваше местоположение'**
  String get yourLocation;

  /// No description provided for @account1.
  ///
  /// In ru, this message translates to:
  /// **'Аккаунт'**
  String get account1;

  /// No description provided for @editAccount.
  ///
  /// In ru, this message translates to:
  /// **'Edit '**
  String get editAccount;

  /// No description provided for @save.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get save;

  /// No description provided for @myBalance.
  ///
  /// In ru, this message translates to:
  /// **'Мой Баланс'**
  String get myBalance;
}

class _L10nDelegate extends LocalizationsDelegate<L10n> {
  const _L10nDelegate();

  @override
  Future<L10n> load(Locale locale) {
    return SynchronousFuture<L10n>(lookupL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru', 'uz'].contains(locale.languageCode);

  @override
  bool shouldReload(_L10nDelegate old) => false;
}

L10n lookupL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return L10nEn();
    case 'ru':
      return L10nRu();
    case 'uz':
      return L10nUz();
  }

  throw FlutterError(
    'L10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
