import SwiftUI

@main
struct TheGoodCornerApp: App {
    
    let dependencyInjection: DependencyInjectionHandler = .init()
    
    var body: some Scene {
        WindowGroup {
           ListingScreen()
                .environmentObject(dependencyInjection.listingViewModel)
        }
    }
}
