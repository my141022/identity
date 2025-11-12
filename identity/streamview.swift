//
//  streamview.swift
//  identity
//
//  Created by 森脇悠太 on 2024/01/04.
//

import UIKit
import SwiftUI
import Castify

class streamview: UIViewController {
    
    private let model = LiveViewModel()

    private var startButton: UIButton!
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = mainColor
        self.navigationController?.navigationBar.barTintColor = mainColor
        self.navigationController?.navigationBar.isTranslucent = false
        navigationItem.leftBarButtonItem = UIBarButtonItem(image:UIImage(systemName:"arrow.left"),
                                                           style: .done,
                                                           target: self,
                                                           action: #selector(backhome))
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = mainColor
        appearance.titleTextAttributes = [NSAttributedString.Key.foregroundColor: UIColor.white]
        self.navigationController?.navigationBar.standardAppearance = appearance
        self.navigationController?.navigationBar.scrollEdgeAppearance = appearance
        if let navigationController = navigationController {
            navigationController.navigationBar.titleTextAttributes = [NSAttributedString.Key.foregroundColor: UIColor.white]
        }
        
        setupUI()
        
    }
    
    private func setupUI() {
        let statusBarHeight = view.window?.windowScene?.statusBarManager?.statusBarFrame.height ?? 0
        let navigationBarHeight = self.navigationController?.navigationBar.frame.size.height ?? 0
        // Assuming `Preview` is a UIView
        let previewView = Castify.Preview(model.broadcaster.media)
        let uiView = HostingView(rootView: previewView)
        uiView.frame = CGRect(x: 0, y: 0, width: screenWidth, height: screenWidth*9/16)
        uiView.backgroundColor = mainColor
        view.addSubview(uiView)

        startButton = UIButton(type: .system)
        startButton.setTitle("Start", for: .normal)
        startButton.addTarget(self, action: #selector(startButtonTapped), for: .touchUpInside)
        startButton.frame = CGRect(x: screenWidth/2 - 40, y: screenHeight*2/3, width: 80, height: 20)
        view.addSubview(startButton)

        // Add layout constraints as needed
    }

    @objc private func startButtonTapped() {
        model.started.toggle()
        updateStartButtonText()
    }

    private func updateStartButtonText() {
        let buttonText = model.started ? "Paused" : "Start"
        startButton.setTitle(buttonText, for: .normal)

        if model.started {
            model.broadcaster.start()
        } else {
            model.broadcaster.pause()
        }
//        model.broadcaster.
    }
    
    @objc func backhome(_ sender : Any) {
        let transition = CATransition()
        transition.duration = 0.4
        transition.type = .push
        transition.subtype = .fromLeft
        view.window?.layer.add(transition, forKey: kCATransition)
        self.dismiss(animated: false, completion: nil)
    }
    

}


class LiveViewModel: ObservableObject, BroadcasterDelegate {
//    let app =
    let broadcaster = Broadcaster(CastifyApp(token: "T3qr2blqudq15q25jkm356j1l4"))
    @Published var state = Broadcaster.State.closed(cause: nil)
    var started = false

    init() {
        broadcaster.delegate = self
        broadcaster.audio = Microphone()
        broadcaster.video = Camera(position: .back)
        broadcaster.audioEncoderSetting = .AAC()
        broadcaster.videoEncoderSetting = .H264(bps: 1_500_000)
    }

    func on(event: Broadcaster.Event, from host: Broadcaster) {
        switch event {
        case .stateChange(let state):
            self.state = state

        case .broadcast(let broadcast):
            print("broadcast: \(broadcast)")

        default: ()
        }
    }
}


class HostingView<T: View>: UIView {

    private(set) var hostingController: UIHostingController<T>
    var rootView: T {
        get { hostingController.rootView }
        set { hostingController.rootView = newValue }
    }

    init(rootView: T, frame: CGRect = .zero) {
        hostingController = UIHostingController(rootView: rootView)

        super.init(frame: frame)

        hostingController.view.backgroundColor = backgroundColor
        hostingController.view.frame = self.bounds
        hostingController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]

        self.addSubview(hostingController.view)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
