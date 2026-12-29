import OSLog
import SwiftData
import SwiftUI

@main
struct CitisenApp: App {
    @State private var prefs: UserPreferencesService
    @State private var location = LocationService()
    @State private var router = AppRouter()
    @State private var places = CitisenApp.makePlacesService()
    @State private var analytics = AnalyticsService()
    @State private var cityService: CityService

    private let modelContainer: ModelContainer = {
        MainActor.assumeIsolated {
            AppModelSchema.makeContainer()
        }
    }()

    private static var usesTestPlaces: Bool {
        #if DEBUG
        ProcessInfo.processInfo.arguments.contains("-citisen-map-tests")
        #else
        false
        #endif
    }

    init() {
        KeychainService.shared.bootstrap(from: AppSecrets.fromBundle())
        let prefs: UserPreferencesService
        if Self.usesTestPlaces, let defaults = UserDefaults(suiteName: "Citisen.MapNavigationTests") {
            defaults.removePersistentDomain(forName: "Citisen.MapNavigationTests")
            prefs = UserPreferencesService(defaults: defaults)
            prefs.onboardingComplete = true
        } else {
            prefs = UserPreferencesService()
            MainActor.assumeIsolated {
                CacheMigrator.runIfNeeded(prefs: prefs)
            }
        }
        PlacePhotoCache.purgeExpired(
            ttl: AppConfig.Spots.photoCacheTTLSeconds,
            diskCapBytes: AppConfig.Spots.photoCacheDiskCapBytes
        )
        _prefs = State(initialValue: prefs)
        _cityService = State(initialValue: CityService(prefs: prefs))
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(prefs)
                .environment(location)
                .environment(router)
                .environment(places)
                .environment(cityService)
                .environment(analytics)
        }
        .modelContainer(modelContainer)
    }

    private static func makePlacesService() -> PlacesService {
        let backend: any PlacesBackend
        if !usesTestPlaces, FeatureFlags.aiCurationEnabled, FeatureFlags.googlePlacesEnabled {
            backend = RemotePlacesBackend()
            AppLog.app.debug("Using RemotePlacesBackend")
        } else {
            backend = MockPlacesBackend()
            AppLog.app.debug("Using MockPlacesBackend")
        }
        return MainActor.assumeIsolated {
            PlacesService(backend: backend)
        }
    }
}
