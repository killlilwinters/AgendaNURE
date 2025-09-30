//
//  DayColumnHeaderView.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 30.09.2025.
//

import UIKit

final class DayColumnHeaderView: UICollectionReusableView {

    static let identifier: String = String(describing: DayColumnHeaderView.self)

    private let label: UILabel = .init()
    private let backgroundView: UIView = .init()

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .systemBackground
        addSubview(label)
        label.translatesAutoresizingMaskIntoConstraints = false
        label.textAlignment = .center
        label.font = .preferredFont(forTextStyle: .body)
        label.adjustsFontForContentSizeCategory = true
        label.numberOfLines = 0
        label.clipsToBounds = true

        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            label.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            label.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8)
        ])
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        label.layer.cornerRadius = label.bounds.height / 2
    }

    func configure(title: String, isCurrentDay: Bool) {
        label.text = title
        if isCurrentDay {
            label.backgroundColor = .systemRed.withAlphaComponent(0.5)
        } else {
            label.backgroundColor = .clear
        }
    }
}
