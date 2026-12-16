//
//  LoadingViewController.swift
//
//  Copyright © 2026 Jumio Corporation. All rights reserved.
//

import UIKit

class LoadingViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var label: UILabel!
    
    // MARK: - Properties
    var style: Style?
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        
        switch style {
        case .loading:
            label.text = "Loading"
        case .uploading:
            label.text = "Uploading"
        case .locating:
            label.text = "Determining location"
        default:
            break
        }
    }
}

// MARK: - Style
extension LoadingViewController {
    enum Style {
        case loading
        case uploading
        case locating
    }
}
