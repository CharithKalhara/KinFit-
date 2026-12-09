import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  private var nativeTabBar: KinfitNativeTabBar?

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

    let tabBar = KinfitNativeTabBar(
      flutterViewController: flutterViewController,
      window: window
    )
    nativeTabBar = tabBar
    tabBar.install()
    window.makeKeyAndVisible()
  }
}

/// Adds a real UIKit tab bar at the window level. Keeping Flutter's original
/// view controller as the window root avoids reparenting it through
/// UITabBarController, and the window overlay stays above Flutter's render view.
@MainActor
private final class KinfitNativeTabBar: NSObject, UITabBarDelegate {
  private weak var flutterViewController: FlutterViewController?
  private weak var window: UIWindow?
  private let tabBar = UITabBar()
  private let tabChannel: FlutterMethodChannel
  private let iconChannel: FlutterMethodChannel

  init(flutterViewController: FlutterViewController, window: UIWindow) {
    self.flutterViewController = flutterViewController
    self.window = window
    tabChannel = FlutterMethodChannel(
      name: "lk.kinfit/native_tabs",
      binaryMessenger: flutterViewController.binaryMessenger
    )
    iconChannel = FlutterMethodChannel(
      name: "lk.kinfit/native_icons",
      binaryMessenger: flutterViewController.binaryMessenger
    )
    super.init()
  }

  func install() {
    guard let flutterViewController else { return }
    guard let window else { return }
    let definitions: [(String, String, String)] = [
      ("Today", "house", "house.fill"),
      ("Exercises", "list.bullet", "list.bullet"),
      ("Progress", "chart.bar", "chart.bar.fill"),
      ("Profile", "person.crop.circle", "person.crop.circle.fill"),
    ]
    let items = definitions.enumerated().map { index, definition in
      let item = UITabBarItem(
        title: definition.0,
        image: UIImage(systemName: definition.1),
        selectedImage: UIImage(systemName: definition.2)
      )
      item.tag = index
      return item
    }

    tabBar.items = items
    tabBar.selectedItem = items.first
    tabBar.delegate = self
    tabBar.translatesAutoresizingMaskIntoConstraints = false
    tabBar.tintColor = UIColor(
      red: 31.0 / 255.0,
      green: 116.0 / 255.0,
      blue: 90.0 / 255.0,
      alpha: 1
    )
    tabBar.isHidden = true
    window.addSubview(tabBar)

    // Keep Flutter's content above the tab bar row. The window safe area
    // leaves the item row above the home indicator while the bar fills below.
    flutterViewController.additionalSafeAreaInsets.bottom = 0
    let tabBarTopConstraint = tabBar.topAnchor.constraint(
      equalTo: window.safeAreaLayoutGuide.bottomAnchor,
      constant: -49
    )
    NSLayoutConstraint.activate([
      tabBar.leadingAnchor.constraint(equalTo: window.leadingAnchor),
      tabBar.trailingAnchor.constraint(equalTo: window.trailingAnchor),
      tabBar.bottomAnchor.constraint(equalTo: window.bottomAnchor),
      tabBarTopConstraint,
    ])

    tabChannel.setMethodCallHandler { [weak self] call, result in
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
        flutterViewController.additionalSafeAreaInsets.bottom = visible ? 49 : 0
        flutterViewController.view.setNeedsLayout()
        flutterViewController.view.layoutIfNeeded()
        if visible {
          window.bringSubviewToFront(self.tabBar)
        }
        window.setNeedsLayout()
        window.layoutIfNeeded()
        result(nil)
      case "setSelectedTab":
        guard let index = call.arguments as? Int,
              let items = self.tabBar.items,
              items.indices.contains(index)
        else {
          result(FlutterError(code: "invalid_argument", message: nil, details: nil))
          return
        }
        self.tabBar.selectedItem = items[index]
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }

    installIconRenderer()
  }

  func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) {
    tabChannel.invokeMethod("selectTab", arguments: item.tag)
  }

  private func installIconRenderer() {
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
      let configuration = UIImage.SymbolConfiguration(
        pointSize: pointSize,
        weight: .medium
      )
      let source = UIImage(systemName: name, withConfiguration: configuration)
        ?? UIImage(
          systemName: "figure.strengthtraining.traditional",
          withConfiguration: configuration
        )
        ?? UIImage(systemName: "dumbbell", withConfiguration: configuration)
      guard let symbol = source?.withTintColor(tint, renderingMode: .alwaysOriginal) else {
        result(nil)
        return
      }

      let rendererFormat = UIGraphicsImageRendererFormat()
      rendererFormat.scale = 4
      rendererFormat.opaque = false
      let renderer = UIGraphicsImageRenderer(
        size: CGSize(width: pointSize, height: pointSize),
        format: rendererFormat
      )
      let data = renderer.image { _ in
        let size = symbol.size
        let scale = min(pointSize / size.width, pointSize / size.height)
        let rect = CGRect(
          x: (pointSize - size.width * scale) / 2,
          y: (pointSize - size.height * scale) / 2,
          width: size.width * scale,
          height: size.height * scale
        )
        symbol.draw(in: rect)
      }.pngData()
      result(data.map { FlutterStandardTypedData(bytes: $0) })
    }
  }
}
