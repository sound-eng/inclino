//
//  ViewController.swift
//  inclino
//
//  Created by oleg.naumenko on 15.09.2021.
//

import UIKit

class ViewController: UIViewController {

    @IBOutlet weak var readngsLabel: UILabel!
    
    private let viewModel = ViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        viewModel.readingUpdate = { [unowned self] in
            self.readngsLabel.text = self.viewModel.currentReading
        }
    }
}

