
import UIKit

final class NavigationHarbor {

    static let shared = NavigationHarbor()

    private weak var anchoredNavigation: TRNavigationController?

    private init() {}

    func moorNavigation(_ nav: UINavigationController) {
        anchoredNavigation = nav as? TRNavigationController
        nav.setNavigationBarHidden(true, animated: false)
    }

    func voyageTo(_ destination: UIViewController, animated: Bool = true) {
        anchoredNavigation?.pushViewController(destination, animated: animated)
    }

    func retreatToPrevious(animated: Bool = true) {
        anchoredNavigation?.popViewController(animated: animated)
    }

    func retreatToOrigin(animated: Bool = true) {
        anchoredNavigation?.popToRootViewController(animated: animated)
    }

    func embarkonGateway() -> UINavigationController {
        let gateway = GatewayScreen()
        let nav = TRNavigationController(rootViewController: gateway)
        nav.setNavigationBarHidden(true, animated: false)
        moorNavigation(nav)
        return nav
    }
}

class TRNavigationController: UINavigationController {
    override func viewDidLoad() {
        super.viewDidLoad()
        setNavigationBarHidden(true, animated: false)
    }
    
    override var shouldAutorotate: Bool {
        return self.topViewController?.shouldAutorotate ?? false
    }
    
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return UIInterfaceOrientationMask(rawValue: (self.topViewController?.supportedInterfaceOrientations)!.rawValue)
    }
    
}
