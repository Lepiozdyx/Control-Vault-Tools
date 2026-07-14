import UIKit
import SwiftUI
import Foundation

class Router {
    static let shared = Router()
    
    private var navigationController: UINavigationController!
        
    private init() {}
    
    func setNavigationController(_ navController: UINavigationController) {
        self.navigationController = navController
        navigationController.isNavigationBarHidden = true
    }
        
    open func getNavigationController() -> UINavigationController {
        return navigationController
    }
    
    open func makeNavBarVisible() {
        navigationController.isNavigationBarHidden = false
    }
    
    open func makeNavBarHidden() {
        navigationController.isNavigationBarHidden = true
    }
    
    open func popViewController() {
        navigationController.popViewController(animated: true)
    }
        
    open func pushViewController(_ viewController: UIViewController) {
        navigationController.pushViewController(viewController, animated: true)
    }
    
    open func presentViewController(_ viewController: UIViewController) {
        guard let root = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap({ $0.windows })
            .first(where: { $0.isKeyWindow })?.rootViewController else { return }
        root.present(viewController, animated: true)
    }
    
    open func pushSwiftUIView<V: View>(_ view: V) {
        let hosting = UIHostingController(rootView: view)
        navigationController.pushViewController(hosting, animated: true)
    }
    
    open func presentSwiftUIView<V: View>(_ view: V) {
        let hosting = UIHostingController(rootView: NavigationView { view })
        hosting.modalPresentationStyle = .pageSheet
        if let sheet = hosting.sheetPresentationController {
            sheet.prefersGrabberVisible = true
        }
        guard let root = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap({ $0.windows })
            .first(where: { $0.isKeyWindow })?.rootViewController else { return }
        root.present(hosting, animated: true)
    }
    
    open func dismissSwiftUIView() {
        let root = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap({ $0.windows })
            .first(where: { $0.isKeyWindow })?.rootViewController
        root?.presentedViewController?.dismiss(animated: true, completion: nil)
    }
}
