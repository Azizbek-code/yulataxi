lib/
│
├── main.dart
├── injection_container.dart           # Dependency injection (get_it)
│
├── core/
│   ├── constants/                     # static qiymatlar (AppColors, TextStyles, Sizes)
│   ├── errors/                        # Exception va Failure klasslari
│   ├── utils/                         # Helper funksiyalar (format, validation)
│   ├── services/                      # Global servislar (location, notification)
│   └── widgets/                       # Reusable UI komponentlar (buttons, textfields)
│
├── application/                       # Bloc/Cubit layer
│   ├── auth/                          # AuthCubit, SignInBloc, RegisterBloc
│   ├── ride/                          # RideBloc (order, cancel, complete)
│   ├── map/                           # MapCubit (current location, destination)
│   ├── driver/                        # Driver status (online/offline)
│   └── payment/                       # PaymentCubit (cash, card)
│
├── domain/                            # Entities va repository abstractlari
│   ├── auth/                          # UserEntity, AuthRepository
│   ├── ride/                          # RideEntity, RideRepository
│   ├── map/                           # LocationEntity, RouteEntity
│   └── payment/                       # PaymentEntity
│
├── infrastructure/                    # Data source va repository implementatsiyasi
│   ├── datasources/
│   │   ├── local/                     # Hive yoki SharedPrefs
│   │   ├── remote/                    # Firebase, REST API
│   │   └── map/                       # OpenStreetMap, Google Maps API client
│   └── repositories/                  # Repository implementatsiyasi (AuthRepoImpl va h.k.)
│
├── presentation/                      # UI qatlam
│   ├── routes/                        # AppRouter, RouteNames
│   ├── screens/
│   │   ├── splash/                    # SplashPage
│   │   ├── auth/                      # Login, Register, OTP verification
│   │   ├── home/                      # HomePage (map, nearby cars)
│   │   ├── ride/                      # RideRequestPage, RideStatusPage
│   │   ├── profile/                   # ProfilePage, EditProfile
│   │   ├── driver/                    # DriverDashboard, RideAcceptPage
│   │   └── payment/                   # PaymentPage
│   └── components/                    # Custom widgets (AppButton, RideCard)
│
└── l10n/                              # Localization files (.arb)
