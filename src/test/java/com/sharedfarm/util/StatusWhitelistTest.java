package com.sharedfarm.util;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

/**
 * StatusWhitelists 回归测试。
 *
 * 覆盖：
 *   - 五类业务状态的白名单命中/拒绝；
 *   - flow_steps JSON 形态 + 长度上限；
 *   - null / 空串 / 越界长度等边界。
 *
 * 任何业务状态新增/改名都必须改 {@link StatusWhitelists} 并同步本测试。
 */
class StatusWhitelistTest {

    // ---------------- plot_status ----------------

    @Test
    @DisplayName("plot: 三个合法值均通过")
    void plot_valid() {
        assertTrue(StatusWhitelists.isValidPlotStatus("空闲"));
        assertTrue(StatusWhitelists.isValidPlotStatus("占用"));
        assertTrue(StatusWhitelists.isValidPlotStatus("维护中"));
    }

    @Test
    @DisplayName("plot: 错别字/未列出值 -> false")
    void plot_invalid() {
        assertFalse(StatusWhitelists.isValidPlotStatus("空 闲"));     // 中间多空格
        assertFalse(StatusWhitelists.isValidPlotStatus("空闲中"));    // 多一字
        assertFalse(StatusWhitelists.isValidPlotStatus("free"));      // 英文
    }

    @Test
    @DisplayName("plot: null / 空串 -> false")
    void plot_nullEmpty() {
        assertFalse(StatusWhitelists.isValidPlotStatus(null));
        assertFalse(StatusWhitelists.isValidPlotStatus(""));
    }

    // ---------------- worker_status ----------------

    @Test
    @DisplayName("worker: 三个合法值均通过")
    void worker_valid() {
        assertTrue(StatusWhitelists.isValidWorkerStatus("在职"));
        assertTrue(StatusWhitelists.isValidWorkerStatus("停用"));
        assertTrue(StatusWhitelists.isValidWorkerStatus("离职"));
    }

    @Test
    @DisplayName("worker: 错别字 -> false")
    void worker_invalid() {
        assertFalse(StatusWhitelists.isValidWorkerStatus("辞职"));
        assertFalse(StatusWhitelists.isValidWorkerStatus("在职中"));
        assertFalse(StatusWhitelists.isValidWorkerStatus(" active"));
    }

    @Test
    @DisplayName("worker: null -> false")
    void worker_null() {
        assertFalse(StatusWhitelists.isValidWorkerStatus(null));
    }

    // ---------------- product_status ----------------

    @Test
    @DisplayName("product: 上架中 / 已下架 通过")
    void product_valid() {
        assertTrue(StatusWhitelists.isValidProductStatus("上架中"));
        assertTrue(StatusWhitelists.isValidProductStatus("已下架"));
    }

    @Test
    @DisplayName("product: 其它写法均拒绝")
    void product_invalid() {
        assertFalse(StatusWhitelists.isValidProductStatus("上架"));
        assertFalse(StatusWhitelists.isValidProductStatus("下架"));
        assertFalse(StatusWhitelists.isValidProductStatus("online"));
        assertFalse(StatusWhitelists.isValidProductStatus(null));
    }

    // ---------------- approval_flow.status ----------------

    @Test
    @DisplayName("approval_flow: 启用 / 停用 通过")
    void approvalFlow_valid() {
        assertTrue(StatusWhitelists.isValidApprovalFlowStatus("启用"));
        assertTrue(StatusWhitelists.isValidApprovalFlowStatus("停用"));
    }

    @Test
    @DisplayName("approval_flow: 其它写法均拒绝")
    void approvalFlow_invalid() {
        assertFalse(StatusWhitelists.isValidApprovalFlowStatus("已启用"));
        assertFalse(StatusWhitelists.isValidApprovalFlowStatus("disabled"));
        assertFalse(StatusWhitelists.isValidApprovalFlowStatus(""));
    }

    // ---------------- business_type ----------------

    @Test
    @DisplayName("business_type: 四个合法值均通过")
    void businessType_valid() {
        assertTrue(StatusWhitelists.isValidBusinessType("farming"));
        assertTrue(StatusWhitelists.isValidBusinessType("adoption"));
        assertTrue(StatusWhitelists.isValidBusinessType("member"));
        assertTrue(StatusWhitelists.isValidBusinessType("refund"));
    }

    @Test
    @DisplayName("business_type: 大小写敏感（数据库枚举为小写）")
    void businessType_caseSensitive() {
        assertFalse(StatusWhitelists.isValidBusinessType("FARMING"));
        assertFalse(StatusWhitelists.isValidBusinessType("Adoption"));
    }

    @Test
    @DisplayName("business_type: 越界值 / null -> false")
    void businessType_invalid() {
        assertFalse(StatusWhitelists.isValidBusinessType("farm"));
        assertFalse(StatusWhitelists.isValidBusinessType(""));
        assertFalse(StatusWhitelists.isValidBusinessType(null));
    }

    // ---------------- flow_steps JSON ----------------

    @Test
    @DisplayName("flow_steps: 标准数组 JSON 通过")
    void flowSteps_valid() {
        assertTrue(StatusWhitelists.isValidFlowStepsJson("[]"));
        assertTrue(StatusWhitelists.isValidFlowStepsJson("[1,2,3]"));
        assertTrue(StatusWhitelists.isValidFlowStepsJson("[{\"step\":\"submit\"}]"));
        assertTrue(StatusWhitelists.isValidFlowStepsJson("  [\n  ]  "));
    }

    @Test
    @DisplayName("flow_steps: 非数组形态（对象/裸值）拒绝")
    void flowSteps_notArray() {
        assertFalse(StatusWhitelists.isValidFlowStepsJson("{}"));
        assertFalse(StatusWhitelists.isValidFlowStepsJson("\"foo\""));
        assertFalse(StatusWhitelists.isValidFlowStepsJson("123"));
        assertFalse(StatusWhitelists.isValidFlowStepsJson(""));
    }

    @Test
    @DisplayName("flow_steps: null 拒绝")
    void flowSteps_null() {
        assertFalse(StatusWhitelists.isValidFlowStepsJson(null));
    }

    @Test
    @DisplayName("flow_steps: 长度超过 2000 拒绝（防存储/渲染炸裂）")
    void flowSteps_tooLong() {
        String big = "[" + "x".repeat(2001) + "]";
        assertFalse(StatusWhitelists.isValidFlowStepsJson(big));
        // 边界：恰好 2000 通过
        String boundary = "[" + "x".repeat(1998) + "]";
        assertTrue(StatusWhitelists.isValidFlowStepsJson(boundary));
    }
}