import UIKit

final class TodoCell: UITableViewCell {

    static let reuseIdentifier = "TodoCell"

    private let checkmarkButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.tintColor = .systemBlue
        return button
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 16)
        label.numberOfLines = 0
        return label
    }()

    var onToggle: (() -> Void)?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        titleLabel.attributedText = nil
        titleLabel.text = nil
        titleLabel.textColor = .label
        titleLabel.font = .systemFont(ofSize: 16)
        onToggle = nil
    }

    private func setupUI() {
        selectionStyle = .none
        contentView.addSubview(checkmarkButton)
        contentView.addSubview(titleLabel)

        checkmarkButton.addTarget(self, action: #selector(toggleTapped), for: .touchUpInside)

        NSLayoutConstraint.activate([
            checkmarkButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            checkmarkButton.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            checkmarkButton.widthAnchor.constraint(equalToConstant: 28),
            checkmarkButton.heightAnchor.constraint(equalToConstant: 28),

            titleLabel.leadingAnchor.constraint(equalTo: checkmarkButton.trailingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            titleLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12),
        ])
    }

    func configure(with item: TodoItem) {
        titleLabel.text = item.title

        let imageName = item.isCompleted ? "checkmark.circle.fill" : "circle"
        checkmarkButton.setImage(UIImage(systemName: imageName), for: .normal)

        if item.isCompleted {
            titleLabel.textColor = .secondaryLabel
            titleLabel.attributedText = NSAttributedString(
                string: item.title,
                attributes: [
                    .strikethroughStyle: NSUnderlineStyle.single.rawValue,
                    .foregroundColor: UIColor.secondaryLabel
                ]
            )
        } else {
            titleLabel.textColor = .label
            titleLabel.attributedText = nil
            titleLabel.text = item.title
        }
    }

    @objc private func toggleTapped() {
        onToggle?()
    }
}
