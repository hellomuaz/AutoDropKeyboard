import UIKit

class KeyboardViewController: UIInputViewController {
    var autoOn = true
    var numsCount = 4 { didSet { updateInfo() } }
    var alphaCount = 1 { didSet { updateInfo() } }
    var numBuf = 0
    var alphaBuf = 0
    let info = UILabel()
    let autoBtn = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()

        let root = UIStackView()
        root.axis = .vertical
        root.distribution = .fillEqually
        root.spacing = 6
        root.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(root)

        let h = view.heightAnchor.constraint(equalToConstant: 290)
        h.priority = UILayoutPriority(999)
        NSLayoutConstraint.activate([
            h,
            root.topAnchor.constraint(equalTo: view.topAnchor, constant: 4),
            root.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -4),
            root.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 3),
            root.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -3)
        ])

        root.addArrangedSubview(settingsRow())
        root.addArrangedSubview(keyRow(Array("1234567890").map { String($0) }))
        root.addArrangedSubview(keyRow(Array("qwertyuiop").map { String($0) }))
        root.addArrangedSubview(keyRow(Array("asdfghjkl").map { String($0) }))
        root.addArrangedSubview(keyRow(Array("zxcvbnm").map { String($0) }))
        root.addArrangedSubview(bottomRow())
        updateInfo()
    }

    // MARK: UI helpers
    func makeButton(_ title: String, _ action: @escaping () -> Void) -> UIButton {
        let b = UIButton(type: .system, primaryAction: UIAction { _ in action() })
        b.setTitle(title, for: .normal)
        b.setTitleColor(.label, for: .normal)
        b.titleLabel?.font = .systemFont(ofSize: 20)
        b.backgroundColor = UIColor.systemGray4
        b.layer.cornerRadius = 6
        return b
    }

    func keyRow(_ keys: [String]) -> UIStackView {
        let s = UIStackView()
        s.axis = .horizontal
        s.distribution = .fillEqually
        s.spacing = 4
        for k in keys {
            s.addArrangedSubview(makeButton(k) { [weak self] in self?.typeKey(k) })
        }
        return s
    }

    func settingsRow() -> UIStackView {
        let s = UIStackView()
        s.axis = .horizontal
        s.distribution = .fillEqually
        s.spacing = 4

        autoBtn.titleLabel?.font = .boldSystemFont(ofSize: 15)
        autoBtn.layer.cornerRadius = 6
        autoBtn.addAction(UIAction { [weak self] _ in
            guard let self = self else { return }
            self.autoOn.toggle()
            self.updateInfo()
        }, for: .touchUpInside)

        info.font = .systemFont(ofSize: 13)
        info.textAlignment = .center
        info.numberOfLines = 2

        let nMinus = makeButton("N-") { [weak self] in
            guard let self = self else { return }
            if self.numsCount > 1 { self.numsCount -= 1 }
        }
        let nPlus = makeButton("N+") { [weak self] in
            guard let self = self else { return }
            if self.numsCount < 10 { self.numsCount += 1 }
        }
        let aMinus = makeButton("A-") { [weak self] in
            guard let self = self else { return }
            if self.alphaCount > 1 { self.alphaCount -= 1 }
        }
        let aPlus = makeButton("A+") { [weak self] in
            guard let self = self else { return }
            if self.alphaCount < 10 { self.alphaCount += 1 }
        }
        for v in [autoBtn, nMinus, nPlus, info, aMinus, aPlus] { s.addArrangedSubview(v) }
        return s
    }

    func bottomRow() -> UIStackView {
        let s = UIStackView()
        s.axis = .horizontal
        s.distribution = .fill
        s.spacing = 4
        let space = makeButton("space") { [weak self] in
            self?.textDocumentProxy.insertText(" ")
        }
        let del = makeButton("⌫") { [weak self] in
            self?.textDocumentProxy.deleteBackward()
            self?.numBuf = 0
            self?.alphaBuf = 0
        }
        let enter = makeButton("Enter") { [weak self] in
            self?.textDocumentProxy.insertText("\n")
            self?.numBuf = 0
            self?.alphaBuf = 0
        }
        s.addArrangedSubview(space)
        s.addArrangedSubview(del)
        s.addArrangedSubview(enter)
        del.widthAnchor.constraint(equalToConstant: 70).isActive = true
        enter.widthAnchor.constraint(equalToConstant: 90).isActive = true
        return s
    }

    func updateInfo() {
        info.text = "Nums \(numsCount)\nAlpha \(alphaCount)"
        autoBtn.setTitle(autoOn ? "Auto ON" : "Auto OFF", for: .normal)
        autoBtn.backgroundColor = autoOn ? UIColor.systemGreen : UIColor.systemGray4
        autoBtn.setTitleColor(autoOn ? .white : .label, for: .normal)
    }

    // MARK: Typing logic
    func typeKey(_ k: String) {
        textDocumentProxy.insertText(k)
        let isDigit = k.rangeOfCharacter(from: .decimalDigits) != nil
        if isDigit {
            alphaBuf = 0
            numBuf += 1
            if autoOn && numBuf >= numsCount {
                numBuf = 0
                textDocumentProxy.insertText("\n")
            }
        } else {
            numBuf = 0
            alphaBuf += 1
            if autoOn && alphaBuf >= alphaCount {
                alphaBuf = 0
                textDocumentProxy.insertText("\n")
            }
        }
    }
}
