import UIKit

// Keys wala hissa: yahan drag typing handle hoti hai
class KeyPad: UIView {
    var onKey: ((String) -> Void)?
    var dragOn = true
    var buttons: [UIButton] = []
    var lastButton: UIButton?

    init(rows: [[String]]) {
        super.init(frame: .zero)
        let root = UIStackView()
        root.axis = .vertical
        root.distribution = .fillEqually
        root.spacing = 5
        root.translatesAutoresizingMaskIntoConstraints = false
        addSubview(root)
        NSLayoutConstraint.activate([
            root.topAnchor.constraint(equalTo: topAnchor),
            root.bottomAnchor.constraint(equalTo: bottomAnchor),
            root.leadingAnchor.constraint(equalTo: leadingAnchor),
            root.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])
        for row in rows {
            let s = UIStackView()
            s.axis = .horizontal
            s.distribution = .fillEqually
            s.spacing = 4
            for k in row {
                let b = UIButton(type: .system)
                b.setTitle(k, for: .normal)
                b.setTitleColor(.label, for: .normal)
                b.titleLabel?.font = .systemFont(ofSize: 20)
                b.backgroundColor = UIColor.systemGray4
                b.layer.cornerRadius = 6
                b.isUserInteractionEnabled = false
                s.addArrangedSubview(b)
                buttons.append(b)
            }
            root.addArrangedSubview(s)
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func button(at p: CGPoint) -> UIButton? {
        for b in buttons {
            let r = b.convert(b.bounds, to: self).insetBy(dx: -2, dy: -2)
            if r.contains(p) { return b }
        }
        return nil
    }

    func press(_ b: UIButton) {
        b.backgroundColor = UIColor.systemGray2
        onKey?(b.title(for: .normal) ?? "")
    }

    func release(_ b: UIButton?) {
        b?.backgroundColor = UIColor.systemGray4
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let t = touches.first else { return }
        if let b = button(at: t.location(in: self)) {
            lastButton = b
            press(b)
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard dragOn, let t = touches.first else { return }
        if let b = button(at: t.location(in: self)), b !== lastButton {
            release(lastButton)
            lastButton = b
            press(b)
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        release(lastButton)
        lastButton = nil
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        release(lastButton)
        lastButton = nil
    }
}

class KeyboardViewController: UIInputViewController {
    // Settings
    var autoNums = true
    var autoAlpha = true
    var autoWords = false
    var enterSends = true
    var speedBased = true
    var dragTyping = true
    var numsCount = 4
    var alphaCount = 1
    var delayMs: Double = 166

    var numBuf = 0
    var alphaBuf = 0

    // UI
    var toggleList: [(UIButton, String, () -> Bool)] = []
    let numsLabel = UILabel()
    let alphaLabel = UILabel()
    let delayLabel = UILabel()
    let slider = UISlider()
    var keyPad: KeyPad!

    override func viewDidLoad() {
        super.viewDidLoad()

        let root = UIStackView()
        root.axis = .vertical
        root.distribution = .fill
        root.spacing = 5
        root.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(root)

        let h = view.heightAnchor.constraint(equalToConstant: 360)
        h.priority = UILayoutPriority(999)
        NSLayoutConstraint.activate([
            h,
            root.topAnchor.constraint(equalTo: view.topAnchor, constant: 4),
            root.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -4),
            root.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 3),
            root.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -3)
        ])

        // Row 1: toggles
        let r1 = UIStackView()
        r1.axis = .horizontal
        r1.distribution = .fillEqually
        r1.spacing = 3
        r1.addArrangedSubview(makeToggle("Nums", { [unowned self] in self.autoNums }, { [unowned self] in self.autoNums.toggle() }))
        r1.addArrangedSubview(makeToggle("Alpha", { [unowned self] in self.autoAlpha }, { [unowned self] in self.autoAlpha.toggle() }))
        r1.addArrangedSubview(makeToggle("Words", { [unowned self] in self.autoWords }, { [unowned self] in self.autoWords.toggle() }))
        r1.addArrangedSubview(makeToggle("Enter=Send", { [unowned self] in self.enterSends }, { [unowned self] in self.enterSends.toggle() }))
        r1.addArrangedSubview(makeToggle("Speed", { [unowned self] in self.speedBased }, { [unowned self] in self.speedBased.toggle() }))
        r1.addArrangedSubview(makeToggle("Drag", { [unowned self] in self.dragTyping }, { [unowned self] in
            self.dragTyping.toggle()
            self.keyPad.dragOn = self.dragTyping
        }))
        r1.heightAnchor.constraint(equalToConstant: 34).isActive = true
        root.addArrangedSubview(r1)

        // Row 2: counts
        let r2 = UIStackView()
        r2.axis = .horizontal
        r2.distribution = .fillEqually
        r2.spacing = 3
        numsLabel.textAlignment = .center
        numsLabel.font = .systemFont(ofSize: 13)
        alphaLabel.textAlignment = .center
        alphaLabel.font = .systemFont(ofSize: 13)
        r2.addArrangedSubview(smallButton("N-") { [unowned self] in if self.numsCount > 1 { self.numsCount -= 1; self.refresh() } })
        r2.addArrangedSubview(numsLabel)
        r2.addArrangedSubview(smallButton("N+") { [unowned self] in if self.numsCount < 10 { self.numsCount += 1; self.refresh() } })
        r2.addArrangedSubview(smallButton("A-") { [unowned self] in if self.alphaCount > 1 { self.alphaCount -= 1; self.refresh() } })
        r2.addArrangedSubview(alphaLabel)
        r2.addArrangedSubview(smallButton("A+") { [unowned self] in if self.alphaCount < 10 { self.alphaCount += 1; self.refresh() } })
        r2.heightAnchor.constraint(equalToConstant: 34).isActive = true
        root.addArrangedSubview(r2)

        // Row 3: delay slider 0 - 1000 ms
        let r3 = UIStackView()
        r3.axis = .horizontal
        r3.spacing = 6
        r3.alignment = .center
        delayLabel.font = .systemFont(ofSize: 13)
        delayLabel.widthAnchor.constraint(equalToConstant: 100).isActive = true
        slider.minimumValue = 0
        slider.maximumValue = 1000
        slider.value = Float(delayMs)
        slider.addAction(UIAction { [unowned self] _ in
            self.delayMs = Double(Int(self.slider.value))
            self.refresh()
        }, for: .valueChanged)
        r3.addArrangedSubview(delayLabel)
        r3.addArrangedSubview(slider)
        r3.heightAnchor.constraint(equalToConstant: 30).isActive = true
        root.addArrangedSubview(r3)

        // Keys
        keyPad = KeyPad(rows: [
            Array("1234567890").map { String($0) },
            Array("qwertyuiop").map { String($0) },
            Array("asdfghjkl").map { String($0) },
            Array("zxcvbnm").map { String($0) }
        ])
        keyPad.dragOn = dragTyping
        keyPad.onKey = { [unowned self] k in self.typeKey(k) }
        root.addArrangedSubview(keyPad)

        // Bottom row
        let bottom = UIStackView()
        bottom.axis = .horizontal
        bottom.distribution = .fill
        bottom.spacing = 4
        let space = smallButton("space") { [unowned self] in
            self.textDocumentProxy.insertText(" ")
            self.numBuf = 0
            self.alphaBuf = 0
            if self.autoWords { self.drop() }
        }
        let del = smallButton("⌫") { [unowned self] in
            self.textDocumentProxy.deleteBackward()
            self.numBuf = 0
            self.alphaBuf = 0
        }
        let enter = smallButton("Enter") { [unowned self] in
            self.textDocumentProxy.insertText("\n")
            self.numBuf = 0
            self.alphaBuf = 0
        }
        bottom.addArrangedSubview(space)
        bottom.addArrangedSubview(del)
        bottom.addArrangedSubview(enter)
        del.widthAnchor.constraint(equalToConstant: 70).isActive = true
        enter.widthAnchor.constraint(equalToConstant: 90).isActive = true
        bottom.heightAnchor.constraint(equalToConstant: 42).isActive = true
        root.addArrangedSubview(bottom)

        refresh()
    }

    // MARK: Helpers
    func smallButton(_ title: String, _ action: @escaping () -> Void) -> UIButton {
        let b = UIButton(type: .system, primaryAction: UIAction { _ in action() })
        b.setTitle(title, for: .normal)
        b.setTitleColor(.label, for: .normal)
        b.titleLabel?.font = .systemFont(ofSize: 17)
        b.backgroundColor = UIColor.systemGray4
        b.layer.cornerRadius = 6
        return b
    }

    func makeToggle(_ title: String, _ get: @escaping () -> Bool, _ flip: @escaping () -> Void) -> UIButton {
        let b = UIButton(type: .system, primaryAction: UIAction { [unowned self] _ in
            flip()
            self.refresh()
        })
        b.titleLabel?.font = .boldSystemFont(ofSize: 11)
        b.titleLabel?.adjustsFontSizeToFitWidth = true
        b.layer.cornerRadius = 6
        toggleList.append((b, title, get))
        return b
    }

    func refresh() {
        for (b, title, get) in toggleList {
            let on = get()
            b.setTitle(title, for: .normal)
            b.backgroundColor = on ? UIColor.systemGreen : UIColor.systemGray4
            b.setTitleColor(on ? .white : .label, for: .normal)
        }
        numsLabel.text = "Nums \(numsCount)"
        alphaLabel.text = "Alpha \(alphaCount)"
        delayLabel.text = "Delay: \(Int(delayMs)) ms"
    }

    // MARK: Typing logic
    func typeKey(_ k: String) {
        textDocumentProxy.insertText(k)
        let isDigit = k.rangeOfCharacter(from: .decimalDigits) != nil
        if isDigit {
            alphaBuf = 0
            numBuf += 1
            if autoNums && numBuf >= numsCount {
                numBuf = 0
                drop()
            }
        } else {
            numBuf = 0
            alphaBuf += 1
            if autoAlpha && alphaBuf >= alphaCount {
                alphaBuf = 0
                drop()
            }
        }
    }

    // Drop = Enter (send). Speed Based ON ho to slider ka delay lagta hai.
    func drop() {
        guard enterSends else { return }
        let d = speedBased ? delayMs : 0
        if d <= 0 {
            textDocumentProxy.insertText("\n")
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + d / 1000.0) { [weak self] in
                self?.textDocumentProxy.insertText("\n")
            }
        }
    }
}
