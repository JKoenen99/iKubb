import Flutter
import UIKit

/// The system's own chrome for the Flutter screens: a `UINavigationBar`,
/// glass `UIButton`s, `UIMenu`s, a `UIGlassEffect` surface for half sheets
/// and `UIAlertController`.
///
/// UIKit draws the material, so refraction, light/dark adaptation, press
/// and menu morphing, Reduce Transparency, Increase Contrast and the
/// user's preferred glass look all follow the system. Before iOS 26 the
/// same components take that system's own look.
///
/// The Dart side is `lib/theme/native_chrome.dart`; both sides exchange
/// plain maps, described there.
enum NativeChrome {
  static let viewType = "kaato/native_chrome"
  static let channelName = "kaato/native_chrome"

  static func register(with registrar: FlutterPluginRegistrar) {
    registrar.register(
      NativeChromeFactory(messenger: registrar.messenger()), withId: viewType)

    let channel = FlutterMethodChannel(
      name: channelName, binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { [weak registrar] call, result in
      guard call.method == "confirm", let args = call.arguments as? [String: Any] else {
        return result(FlutterMethodNotImplemented)
      }
      guard let presenter = topController(from: registrar?.viewController) else {
        return result(
          FlutterError(code: "no_view", message: "No view controller to present on", details: nil))
      }
      presentConfirm(args, on: presenter, result: result)
    }
  }

  private static func topController(from root: UIViewController?) -> UIViewController? {
    var top = root
    while let next = top?.presentedViewController, !next.isBeingDismissed { top = next }
    return top
  }

  private static func presentConfirm(
    _ args: [String: Any], on presenter: UIViewController, result: @escaping FlutterResult
  ) {
    let alert = UIAlertController(
      title: args["title"] as? String, message: args["message"] as? String,
      preferredStyle: .alert)
    alert.overrideUserInterfaceStyle = interfaceStyle(args)
    alert.addAction(
      UIAlertAction(title: args["cancel"] as? String, style: .cancel) { _ in result(false) })
    let destructive = args["destructive"] as? Bool ?? false
    alert.addAction(
      UIAlertAction(title: args["confirm"] as? String, style: destructive ? .destructive : .default)
      { _ in result(true) })
    presenter.present(alert, animated: true)
  }

  static func interfaceStyle(_ params: [String: Any]) -> UIUserInterfaceStyle {
    // The theme can be set inside the app, apart from the system's.
    (params["dark"] as? Bool ?? false) ? .dark : .light
  }

  static func color(_ value: Any?) -> UIColor? {
    guard let argb = (value as? NSNumber)?.uint32Value else { return nil }
    return UIColor(
      red: CGFloat((argb >> 16) & 0xFF) / 255, green: CGFloat((argb >> 8) & 0xFF) / 255,
      blue: CGFloat(argb & 0xFF) / 255, alpha: CGFloat((argb >> 24) & 0xFF) / 255)
  }

  /// White or black, whichever [value] is closest to. Tinted glass shows
  /// only those two as they are: any other color, even a near-white one,
  /// gets the vibrancy treatment and can fade into the tint.
  static func labelColor(_ value: Any?) -> UIColor? {
    var white: CGFloat = 0
    guard let color = color(value), color.getWhite(&white, alpha: nil) else { return nil }
    return white > 0.5 ? .white : .black
  }

  static func image(_ value: Any?) -> UIImage? {
    (value as? String).flatMap { UIImage(systemName: $0) }
  }

  static func menu(_ value: Any?, send: @escaping (String) -> Void) -> UIMenu? {
    guard let items = value as? [[String: Any]], !items.isEmpty else { return nil }
    return UIMenu(
      children: items.map { item in
        let id = item["id"] as? String ?? ""
        return UIAction(
          title: item["label"] as? String ?? "", image: image(item["symbol"]),
          attributes: (item["destructive"] as? Bool ?? false) ? .destructive : [],
          state: (item["selected"] as? Bool ?? false) ? .on : .off
        ) { _ in send(id) }
      })
  }
}

private final class NativeChromeFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    FlutterStandardMessageCodec.sharedInstance()
  }

  func create(
    withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?
  ) -> FlutterPlatformView {
    NativeChromePlatformView(
      frame: frame, viewId: viewId, params: args as? [String: Any] ?? [:], messenger: messenger)
  }
}

private protocol ChromeContent: UIView {
  func apply(_ params: [String: Any], animated: Bool)
}

private final class NativeChromePlatformView: NSObject, FlutterPlatformView {
  private let content: ChromeContent
  private let channel: FlutterMethodChannel

  init(frame: CGRect, viewId: Int64, params: [String: Any], messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "\(NativeChrome.viewType)/\(viewId)", binaryMessenger: messenger)
    self.channel = channel
    let send: (String) -> Void = { [weak channel] id in
      channel?.invokeMethod("action", arguments: id)
    }
    switch params["kind"] as? String {
    case "bar": content = BarContent(send: send)
    case "menu": content = MenuContent(send: send)
    case "surface": content = SurfaceContent()
    default: content = ButtonsContent(send: send)
    }
    super.init()
    content.frame = frame
    content.backgroundColor = .clear
    // Same ceiling as the Flutter text (app.dart clamps Dynamic Type).
    content.maximumContentSizeCategory = .accessibilityLarge
    update(params, animated: false)
    channel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "update", let params = call.arguments as? [String: Any] else {
        return result(FlutterMethodNotImplemented)
      }
      self?.update(params, animated: true)
      result(nil)
    }
  }

  deinit { channel.setMethodCallHandler(nil) }

  func view() -> UIView { content }

  private func update(_ params: [String: Any], animated: Bool) {
    content.overrideUserInterfaceStyle = NativeChrome.interfaceStyle(params)
    content.apply(params, animated: animated)
  }
}

// MARK: - Navigation bar

/// A `UINavigationBar` with only its buttons: iOS 26 puts the trailing
/// items in one shared glass group by itself. The title stays in Flutter
/// (brand font), beneath this view.
private final class BarContent: UIView, ChromeContent {
  private static let rowHeight: CGFloat = 44

  private let bar = UINavigationBar()
  private let item = UINavigationItem()
  private let send: (String) -> Void
  private var structure: [String] = []

  init(send: @escaping (String) -> Void) {
    self.send = send
    super.init(frame: .zero)
    let appearance = UINavigationBarAppearance()
    appearance.configureWithTransparentBackground()
    bar.standardAppearance = appearance
    bar.scrollEdgeAppearance = appearance
    bar.compactAppearance = appearance
    bar.tintColor = .label
    bar.items = [item]
    bar.translatesAutoresizingMaskIntoConstraints = false
    addSubview(bar)
    NSLayoutConstraint.activate([
      bar.leadingAnchor.constraint(equalTo: leadingAnchor),
      bar.trailingAnchor.constraint(equalTo: trailingAnchor),
      // The buttons fill the top 44 pt; since iOS 26 the bar itself is
      // taller, so centering the bar would put them above the middle.
      bar.topAnchor.constraint(equalTo: centerYAnchor, constant: -Self.rowHeight / 2),
    ])
  }

  required init?(coder: NSCoder) { fatalError("not used") }

  func apply(_ params: [String: Any], animated: Bool) {
    let leading = params["leading"] as? [[String: Any]] ?? []
    let trailing = params["trailing"] as? [[String: Any]] ?? []
    // Undo switches on and off with every throw: rebuild the items only
    // when they really differ, so that does not animate the whole group.
    let structure = [leading, trailing].flatMap { group in
      ["|"] + group.map { "\($0["id"] ?? "") \($0["symbol"] ?? "") \($0["title"] ?? "")" }
    }
    if structure != self.structure {
      self.structure = structure
      item.setLeftBarButtonItems(leading.map(makeItem), animated: animated)
      // UIKit lists trailing items from the edge inwards.
      item.setRightBarButtonItems(trailing.reversed().map(makeItem), animated: animated)
    }
    configure(item.leftBarButtonItems, leading)
    configure(item.rightBarButtonItems, trailing.reversed())
  }

  private func makeItem(_ spec: [String: Any]) -> UIBarButtonItem {
    let id = spec["id"] as? String ?? ""
    // A primary action supplies the item's title and image.
    let title = spec["title"] as? String
    return UIBarButtonItem(
      primaryAction: UIAction(
        title: title ?? "", image: title == nil ? NativeChrome.image(spec["symbol"]) : nil
      ) { [send] _ in send(id) })
  }

  private func configure(_ items: [UIBarButtonItem]?, _ specs: [[String: Any]]) {
    for (item, spec) in zip(items ?? [], specs) {
      item.isEnabled = spec["enabled"] as? Bool ?? true
      item.accessibilityLabel = spec["label"] as? String
      if let menu = NativeChrome.menu(spec["menu"], send: send) {
        // Without a primary action a tap opens the menu.
        item.primaryAction = nil
        item.image = NativeChrome.image(spec["symbol"])
        item.menu = menu
      }
    }
  }
}

// MARK: - Buttons

/// One or more buttons in a row: `glass()` for secondary actions,
/// `prominentGlass()` for the one primary action. No glass bar behind
/// them, since glass must not sit on glass.
private final class ButtonsContent: UIView, ChromeContent {
  /// Room around the buttons for the press animation and shadow; the Dart
  /// side adds the same amount to the view (`NativeButtons.bleed`).
  private static let bleed: CGFloat = 8

  private let stack = UIStackView()
  private let send: (String) -> Void
  private var structure: [String] = []

  init(send: @escaping (String) -> Void) {
    self.send = send
    super.init(frame: .zero)
    stack.spacing = 12
    stack.translatesAutoresizingMaskIntoConstraints = false
    addSubview(stack)
    NSLayoutConstraint.activate([
      stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Self.bleed),
      stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -Self.bleed),
      stack.topAnchor.constraint(equalTo: topAnchor, constant: Self.bleed),
      stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -Self.bleed),
    ])
  }

  required init?(coder: NSCoder) { fatalError("not used") }

  func apply(_ params: [String: Any], animated: Bool) {
    let specs = params["buttons"] as? [[String: Any]] ?? []
    let structure = specs.map { "\($0["id"] ?? "") \($0["flex"] ?? "")" }
    if structure != self.structure {
      self.structure = structure
      rebuild(specs)
    }
    for (view, spec) in zip(stack.arrangedSubviews, specs) {
      if let button = view as? UIButton { configure(button, spec) }
    }
  }

  private func rebuild(_ specs: [[String: Any]]) {
    stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
    var first: (view: UIView, flex: CGFloat)?
    for spec in specs {
      let id = spec["id"] as? String ?? ""
      let button = UIButton(
        configuration: .plain(), primaryAction: UIAction { [send] _ in send(id) })
      stack.addArrangedSubview(button)
      let flex = CGFloat((spec["flex"] as? NSNumber)?.doubleValue ?? 1)
      if let first {
        button.widthAnchor.constraint(
          equalTo: first.view.widthAnchor, multiplier: flex / first.flex
        ).isActive = true
      } else {
        first = (button, flex)
      }
    }
  }

  private func configure(_ button: UIButton, _ spec: [String: Any]) {
    let enabled = spec["enabled"] as? Bool ?? true
    let primary = spec["primary"] as? Bool ?? false
    var config: UIButton.Configuration
    if #available(iOS 26.0, *) {
      config = primary ? .prominentGlass() : .glass()
    } else {
      config = primary ? .filled() : .gray()
    }
    if primary && enabled {
      // Disabled buttons keep the system's own dimmed colors.
      config.baseBackgroundColor = NativeChrome.color(spec["tint"])
      config.baseForegroundColor = NativeChrome.labelColor(spec["onTint"])
    } else if !primary {
      config.baseForegroundColor = .label
    }
    config.cornerStyle = .capsule
    config.title = spec["title"] as? String
    config.titleLineBreakMode = .byTruncatingTail
    config.titleTextAttributesTransformer = .init { attributes in
      var attributes = attributes
      attributes.font = .preferredFont(forTextStyle: .headline)
      return attributes
    }
    config.image = NativeChrome.image(spec["symbol"])
    config.imagePlacement = .trailing
    config.imagePadding = config.title == nil ? 0 : 8
    config.contentInsets = .init(top: 4, leading: 12, bottom: 4, trailing: 12)
    button.configuration = config
    button.isEnabled = enabled
    button.accessibilityLabel = spec["label"] as? String
    button.titleLabel?.adjustsFontSizeToFitWidth = true
    button.titleLabel?.minimumScaleFactor = 0.7
  }
}

// MARK: - Menu

/// An invisible button over a Flutter-drawn field that opens a `UIMenu`
/// from it.
private final class MenuContent: UIView, ChromeContent {
  private let button = UIButton(type: .custom)
  private let send: (String) -> Void

  init(send: @escaping (String) -> Void) {
    self.send = send
    super.init(frame: .zero)
    button.showsMenuAsPrimaryAction = true
    button.frame = bounds
    button.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    addSubview(button)
  }

  required init?(coder: NSCoder) { fatalError("not used") }

  func apply(_ params: [String: Any], animated: Bool) {
    button.menu = NativeChrome.menu(params["items"], send: send)
    button.accessibilityLabel = params["label"] as? String
    button.accessibilityValue = params["value"] as? String
  }
}

// MARK: - Surface

/// The material behind a half sheet.
private final class SurfaceContent: UIView, ChromeContent {
  private let effectView = UIVisualEffectView()

  init() {
    super.init(frame: .zero)
    isUserInteractionEnabled = false
    effectView.frame = bounds
    effectView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    addSubview(effectView)
  }

  required init?(coder: NSCoder) { fatalError("not used") }

  func apply(_ params: [String: Any], animated: Bool) {
    let radius = CGFloat((params["radius"] as? NSNumber)?.doubleValue ?? 0)
    if #available(iOS 26.0, *) {
      effectView.effect = UIGlassEffect(style: .regular)
      effectView.cornerConfiguration = .corners(radius: .fixed(radius))
    } else {
      effectView.effect = UIBlurEffect(style: .systemThickMaterial)
      effectView.layer.cornerRadius = radius
      effectView.layer.cornerCurve = .continuous
      effectView.clipsToBounds = true
    }
  }
}
