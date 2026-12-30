import XCTest

class ParseConfig: XCTestCase {
    func testButtonNoAction() {
        let buttonNoActionFixture = """
            [  { "type": "staticButton",  "title": "Pew" } ]
        """.data(using: .utf8)!
        let result = try? JSONDecoder().decode([BarItemDefinition].self, from: buttonNoActionFixture)
        guard case .staticButton("Pew")? = result?.first?.type else {
            XCTFail()
            return
        }
        guard result?.first?.actions.count == 0 else {
            XCTFail()
            return
        }
    }

    func testButtonKeyCodeAction() {
        let buttonKeycodeFixture = """
            [  { "type": "staticButton",  "title": "Pew", "actions": [ { "trigger": "singleTap", "action": "hidKey", "keycode": 123 } ] } ]
        """.data(using: .utf8)!
        let result = try? JSONDecoder().decode([BarItemDefinition].self, from: buttonKeycodeFixture)
        guard case .staticButton("Pew")? = result?.first?.type else {
            XCTFail()
            return
        }
        guard case .hidKey(keycode: 123)? = result?.first?.actions.filter({ $0.trigger == .singleTap }).first?.value else {
            XCTFail()
            return
        }
    }
    
    func testButtonKeyCodeLegacyAction() {
        let buttonKeycodeFixture = """
            [  { "type": "staticButton",  "title": "Pew", "action": "hidKey", "keycode": 123 } ]
        """.data(using: .utf8)!
        let result = try? JSONDecoder().decode([BarItemDefinition].self, from: buttonKeycodeFixture)
        guard case .staticButton("Pew")? = result?.first?.type else {
            XCTFail()
            return
        }
        guard case .hidKey(keycode: 123)? = result?.first?.legacyAction else {
            XCTFail()
            return
        }
    }

    func testPredefinedItem() {
        let buttonKeycodeFixture = """
            [  { "type": "escape" } ]
        """.data(using: .utf8)!
        let result = try? JSONDecoder().decode([BarItemDefinition].self, from: buttonKeycodeFixture)
        guard case .staticButton("esc")? = result?.first?.type else {
            XCTFail()
            return
        }
        guard case .keyPress(keycode: 53)? = result?.first?.actions.filter({ $0.trigger == .singleTap }).first?.value else {
            XCTFail()
            return
        }
    }

    func testCodexItemsAndKeyCombo() {
        let fixture = """
            [
              {
                "type": "staticButton",
                "title": "",
                "image": { "systemName": "bubble.left.and.bubble.right" },
                "action": "keyCombo",
                "keycode": 45,
                "modifiers": ["command", "option"]
              },
              { "type": "codexToday", "refreshInterval": 20 },
              { "type": "codexQuota", "refreshInterval": 30 }
            ]
        """.data(using: .utf8)!

        let result = try? JSONDecoder().decode([BarItemDefinition].self, from: fixture)
        XCTAssertEqual(result?.count, 3)

        guard case let .keyCombo(keycode, modifiers)? = result?.first?.legacyAction else {
            return XCTFail("Expected keyCombo action")
        }
        XCTAssertEqual(keycode, 45)
        XCTAssertEqual(modifiers, ["command", "option"])
        guard case let .image(source)? = result?.first?.additionalParameters[.image] else {
            return XCTFail("Expected SF Symbol image source")
        }
        XCTAssertNotNil(source.image)

        guard case .codexToday(refreshInterval: 20)? = result?[1].type else {
            return XCTFail("Expected codexToday item")
        }
        guard case .codexQuota(refreshInterval: 30)? = result?[2].type else {
            return XCTFail("Expected codexQuota item")
        }
    }

    func testCodexItemsDefaultToTenSecondRefresh() throws {
        let fixture = """
            [
              { "type": "codexToday" },
              { "type": "codexQuota" }
            ]
        """.data(using: .utf8)!

        let result = try JSONDecoder().decode([BarItemDefinition].self, from: fixture)
        guard case .codexToday(refreshInterval: 10) = result[0].type else {
            return XCTFail("Expected a 10-second codexToday default")
        }
        guard case .codexQuota(refreshInterval: 10) = result[1].type else {
            return XCTFail("Expected a 10-second codexQuota default")
        }
    }

    func testExtendedWidthForPredefinedItem() {
        let buttonKeycodeFixture = """
            [  { "type": "escape", "width": 110}, ]
        """.data(using: .utf8)!
        let result = try? JSONDecoder().decode([BarItemDefinition].self, from: buttonKeycodeFixture)
        guard case .staticButton("esc")? = result?.first?.type else {
            XCTFail()
            return
        }
        guard case .keyPress(keycode: 53)? = result?.first?.actions.filter({ $0.trigger == .singleTap }).first?.value else {
            XCTFail()
            return
        }
        guard case .width(110)? = result?.first?.additionalParameters[.width] else {
            XCTFail()
            return
        }
    }

    func testAgentStatus() {
        let agentStatusFixture = """
            [  { "type": "agentStatus", "width": 190 } ]
        """.data(using: .utf8)!
        let result = try? JSONDecoder().decode([BarItemDefinition].self, from: agentStatusFixture)
        guard case .agentStatus? = result?.first?.type else {
            XCTFail()
            return
        }
        guard case .width(190)? = result?.first?.additionalParameters[.width] else {
            XCTFail()
            return
        }
    }

    /// source 必须可缺省 —— barItemDefinitions() 用的是 try!，必填会让只写了
    /// { "type": "agentStatusList" } 的配置解码抛错并直接崩溃
    func testAgentStatusListWithoutSource() {
        let fixture = """
            [  { "type": "agentStatusList", "width": 420 } ]
        """.data(using: .utf8)!
        let result = try? JSONDecoder().decode([BarItemDefinition].self, from: fixture)
        guard case .agentStatusList(source: .none, refreshInterval: 5.0, compactCount: 2)? = result?.first?.type else {
            XCTFail()
            return
        }
        guard case .width(420)? = result?.first?.additionalParameters[.width] else {
            XCTFail()
            return
        }
    }

    func testAgentStatusListWithSourceAndCompactCount() {
        let fixture = """
            [  { "type": "agentStatusList", "source": { "inline": "x.sh --json-all" }, "refreshInterval": 4, "compactCount": 3 } ]
        """.data(using: .utf8)!
        let result = try? JSONDecoder().decode([BarItemDefinition].self, from: fixture)
        guard case .agentStatusList(source: .some, refreshInterval: 4.0, compactCount: 3)? = result?.first?.type else {
            XCTFail()
            return
        }
    }

    /// itemWidth 是每个子组件的固定宽度，width 是容器总宽上限 —— 两个键互不干扰，
    /// 同时出现时必须各自解出各自的值
    func testAgentStatusListItemWidth() {
        let fixture = """
            [  { "type": "agentStatusList", "itemWidth": 220, "width": 480 } ]
        """.data(using: .utf8)!
        let result = try? JSONDecoder().decode([BarItemDefinition].self, from: fixture)
        guard case .itemWidth(220)? = result?.first?.additionalParameters[.itemWidth] else {
            XCTFail()
            return
        }
        guard case .width(480)? = result?.first?.additionalParameters[.width] else {
            XCTFail()
            return
        }
    }

    /// itemWidth 必须可缺省：不写时解码不抛错，且该参数不存在（子组件走内容自适应）
    func testAgentStatusListWithoutItemWidth() {
        let fixture = """
            [  { "type": "agentStatusList", "source": { "inline": "x.sh --json-all" } } ]
        """.data(using: .utf8)!
        let result = try? JSONDecoder().decode([BarItemDefinition].self, from: fixture)
        guard case .agentStatusList? = result?.first?.type else {
            XCTFail()
            return
        }
        if case .itemWidth? = result?.first?.additionalParameters[.itemWidth] {
            XCTFail()
        }
    }

    /// rightMargin 是容器右侧留白，与 width（展开态上限）、itemWidth（子组件宽度）
    /// 互不干扰 —— 三个键同时出现时必须各自解出各自的值
    func testAgentStatusListRightMargin() {
        let fixture = """
            [  { "type": "agentStatusList", "rightMargin": 16, "itemWidth": 220, "width": 480 } ]
        """.data(using: .utf8)!
        let result = try? JSONDecoder().decode([BarItemDefinition].self, from: fixture)
        guard case .rightMargin(16)? = result?.first?.additionalParameters[.rightMargin] else {
            XCTFail()
            return
        }
        guard case .itemWidth(220)? = result?.first?.additionalParameters[.itemWidth] else {
            XCTFail()
            return
        }
        guard case .width(480)? = result?.first?.additionalParameters[.width] else {
            XCTFail()
            return
        }
    }

    /// rightMargin 必须可缺省：不写时解码不抛错，且该参数不存在（用默认留白）
    func testAgentStatusListWithoutRightMargin() {
        let fixture = """
            [  { "type": "agentStatusList", "source": { "inline": "x.sh --json-all" } } ]
        """.data(using: .utf8)!
        let result = try? JSONDecoder().decode([BarItemDefinition].self, from: fixture)
        guard case .agentStatusList? = result?.first?.type else {
            XCTFail()
            return
        }
        if case .rightMargin? = result?.first?.additionalParameters[.rightMargin] {
            XCTFail()
        }
    }

    /// 左侧显示位的内容：title 与 image 都要能解出来，两个同时出现时互不覆盖
    func testAgentStatusListLeftSlotTitleAndImage() {
        let fixture = """
            [  { "type": "agentStatusList", "title": "Codex", "image": { "systemName": "terminal" } } ]
        """.data(using: .utf8)!
        let result = try? JSONDecoder().decode([BarItemDefinition].self, from: fixture)
        guard case let .title(value)? = result?.first?.additionalParameters[.title] else {
            XCTFail()
            return
        }
        XCTAssertEqual(value, "Codex")
        guard case let .image(source)? = result?.first?.additionalParameters[.image] else {
            XCTFail()
            return
        }
        XCTAssertNotNil(source.image)
    }

    /// 左侧显示位的外观：bordered 与 background 要能跟 title / image 同时解出来，
    /// 四个键互不覆盖（显示位按 bordered / background 决定自己的底色）
    func testAgentStatusListLeftSlotStyleParameters() {
        let fixture = """
            [  { "type": "agentStatusList", "title": "Codex", "image": { "systemName": "terminal" }, "bordered": false, "background": "#334455" } ]
        """.data(using: .utf8)!
        let result = try? JSONDecoder().decode([BarItemDefinition].self, from: fixture)
        guard case let .title(value)? = result?.first?.additionalParameters[.title] else {
            XCTFail()
            return
        }
        XCTAssertEqual(value, "Codex")
        guard case let .bordered(bordered)? = result?.first?.additionalParameters[.bordered] else {
            XCTFail()
            return
        }
        XCTAssertFalse(bordered)
        guard case let .background(color)? = result?.first?.additionalParameters[.background] else {
            XCTFail()
            return
        }
        XCTAssertNotNil(color)
    }
}
