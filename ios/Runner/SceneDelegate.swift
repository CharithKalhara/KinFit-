import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    super.scene(scene, willConnectTo: session, options: connectionOptions)

    guard let window = self.window,
          let flutterViewController = window.rootViewController as? FlutterViewController
    else {
      return
    }

    window.rootViewController = KinfitNativeTabController(
      flutterViewController: flutterViewController
    )
    window.makeKeyAndVisible()
  }
}

/// Hosts Flutter's screens inside the content area of UIKit's real tab
/// controller. UIKit owns and renders the tab bar, so iOS 26 supplies its
/// system Liquid Glass appearance without a Flutter imitation.
@MainActor
private final class KinfitNativeTabController: UITabBarController,
  UITabBarControllerDelegate
{
  private let flutterViewController: FlutterViewController
  private let channel: FlutterMethodChannel
  private let iconChannel: FlutterMethodChannel

  init(flutterViewController: FlutterViewController) {
    self.flutterViewController = flutterViewController
    self.channel = FlutterMethodChannel(
      name: "lk.kinfit/native_tabs",
      binaryMessenger: flutterViewController.binaryMessenger
    )
    self.iconChannel = FlutterMethodChannel(
      name: "lk.kinfit/native_icons",
      binaryMessenger: flutterViewController.binaryMessenger
    )
    super.init(nibName: nil, bundle: nil)
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func viewDidLoad() {
    super.viewDidLoad()

    let definitions: [(String, String, String)] = [
      ("Today", "house", "house.fill"),
      ("Exercises", "list.bullet", "list.bullet"),
      ("Progress", "chart.bar", "chart.bar.fill"),
      ("Profile", "person.crop.circle", "person.crop.circle.fill"),
    ]
    let tabs = definitions.map { title, imageName, selectedImageName in
      let controller = UIViewController()
      controller.view.backgroundColor = .clear
      controller.view.isOpaque = false
      controller.tabBarItem = UITabBarItem(
        title: title,
        image: UIImage(systemName: imageName),
        selectedImage: UIImage(systemName: selectedImageName)
      )
      return controller
    }

    setViewControllers(tabs, animated: false)
    delegate = self
    tabBar.tintColor = UIColor(
      red: 31.0 / 255.0,
      green: 116.0 / 255.0,
      blue: 90.0 / 255.0,
      alpha: 1
    )
    tabBar.isHidden = true
    if let selectedViewController {
      attachFlutter(to: selectedViewController)
    }

    channel.setMethodCallHandler { [weak self] call, result in
      guard let self else {
        result(FlutterError(code: "unavailable", message: nil, details: nil))
        return
      }

      switch call.method {
      case "setTabBarVisible":
        guard let visible = call.arguments as? Bool else {
          result(FlutterError(code: "invalid_argument", message: nil, details: nil))
          return
        }
        self.tabBar.isHidden = !visible
        self.view.setNeedsLayout()
        self.view.layoutIfNeeded()
        result(nil)
      case "setSelectedTab":
        guard let index = call.arguments as? Int,
              self.viewControllers?.indices.contains(index) == true
        else {
          result(FlutterError(code: "invalid_argument", message: nil, details: nil))
          return
        }
        self.selectedIndex = index
        if let selectedViewController = self.selectedViewController {
          self.attachFlutter(to: selectedViewController)
        }
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }

    iconChannel.setMethodCallHandler { call, result in
      guard call.method == "renderSymbol",
            let arguments = call.arguments as? [String: Any],
            let name = arguments["name"] as? String,
            let sizeValue = arguments["size"] as? NSNumber,
            let argbValue = arguments["argb"] as? NSNumber
      else {
        result(FlutterMethodNotImplemented)
        return
      }

      let pointSize = CGFloat(sizeValue.doubleValue)
      let argb = argbValue.uint32Value
      let tint = UIColor(
        red: CGFloat((argb >> 16) & 0xFF) / 255,
        green: CGFloat((argb >> 8) & 0xFF) / 255,
        blue: CGFloat(argb & 0xFF) / 255,
        alpha: CGFloat((argb >> 24) & 0xFF) / 255
      )
      let symbolConfiguration = UIImage.SymbolConfiguration(
        pointSize: pointSize,
        weight: .regular
      )
      let sourceSymbol = UIImage(
        systemName: name,
        withConfiguration: symbolConfiguration
      ) ?? UIImage(systemName: "circle", withConfiguration: symbolConfiguration)
      guard let symbol = sourceSymbol?.withTintColor(
        tint,
        renderingMode: .alwaysOriginal
      ) else {
        result(nil)
        return
      }

      let renderer = UIGraphicsImageRenderer(
        size: CGSize(width: pointSize, height: pointSize)
      )
      let data = renderer.image { _ in
        let imageSize = symbol.size
        let scale = min(pointSize / imageSize.width, pointSize / imageSize.height)
        let rect = CGRect(
          x: (pointSize - imageSize.width * scale) / 2,
          y: (pointSize - imageSize.height * scale) / 2,
          width: imageSize.width * scale,
          height: imageSize.height * scale
        )
        symbol.draw(in: rect)
      }.pngData()
      if let data {
        result(FlutterStandardTypedData(bytes: data))
      } else {
        result(nil)
      }
    }
  }

  func tabBarController(
    _ tabBarController: UITabBarController,
    didSelect viewController: UIViewController
  ) {
    attachFlutter(to: viewController)
    channel.invokeMethod("selectTab", arguments: selectedIndex)
  }

  private func attachFlutter(to host: UIViewController) {
    let needsContainment = flutterViewController.parent == nil
    if needsContainment {
      addChild(flutterViewController)
    }

    flutterViewController.view.removeFromSuperview()
    flutterViewController.view.translatesAutoresizingMaskIntoConstraints = false
    host.view.addSubview(flutterViewController.view)
    NSLayoutConstraint.activate([
      flutterViewController.view.leadingAnchor.constraint(equalTo: host.view.leadingAnchor),
      flutterViewController.view.trailingAnchor.constraint(equalTo: host.view.trailingAnchor),
      flutterViewController.view.topAnchor.constraint(equalTo: host.view.topAnchor),
      flutterViewController.view.bottomAnchor.constraint(equalTo: host.view.bottomAnchor),
    ])

    if needsContainment {
      flutterViewController.didMove(toParent: self)
    }
  }
}
