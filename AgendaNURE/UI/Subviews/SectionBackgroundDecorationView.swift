//
//  SectionBackgroundDecorationView.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 30.09.2025.
//

import UIKit

final class SectionBackgroundDecorationView: UICollectionReusableView {
    
    static let elementKind = "SectionBackgroundDecorationView"

    override init(frame: CGRect) {
        super.init(frame: frame)
        configure()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configure() {
        backgroundColor = .clear
        layer.borderColor = UIColor.systemGray4.cgColor
        layer.borderWidth = 1
        layer.cornerRadius = 8
    }
}
