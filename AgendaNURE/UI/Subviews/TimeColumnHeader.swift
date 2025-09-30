//
//  TimeColumnHeader.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 30.09.2025.
//

import UIKit

final class TimeColumnHeader: UICollectionReusableView {

    static let identifier: String = String(describing: TimeColumnHeader.self)

    private let startLabel: UILabel
    private let endLabel: UILabel

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override init(frame: CGRect) {
        startLabel = .init(frame: .zero)
        startLabel.textAlignment = .right
        startLabel.font = .preferredFont(forTextStyle: .body)
        startLabel.adjustsFontForContentSizeCategory = true

        endLabel = .init(frame: .zero)
        endLabel.textAlignment = .right
        endLabel.font = .preferredFont(forTextStyle: .body)
        endLabel.adjustsFontForContentSizeCategory = true
        super.init(frame: frame)

        let stackView = UIStackView(arrangedSubviews: [startLabel, endLabel])
        stackView.axis = .vertical
        stackView.spacing = 4

        addSubview(stackView)
        stackView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor),
            stackView.topAnchor.constraint(equalTo: topAnchor, constant: 4),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -4)
        ])
    }

    func configure(startTime: String, endTime: String) {
        startLabel.text = startTime
        endLabel.text = endTime
    }
}
