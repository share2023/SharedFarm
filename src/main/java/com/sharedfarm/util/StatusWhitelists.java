package com.sharedfarm.util;

import java.util.Set;
import java.util.regex.Pattern;

/**
 * 共享白名单。
 *
 * 集中维护所有业务状态的合法取值，servlets 应当通过本类判定，禁止继续在散落各处的硬编码。
 *
 * 同步约束（手工保持）：
 *   1. 与 JSP 表单 &lt;option&gt; 的 value 取值一致；
 *   2. 与数据库 CHECK 约束（如有）一致；
 *   3. 修改前先更新测试，再改本类，再改调用方。
 *
 * 后续 P1-2 阶段计划把 servlets 内的硬编码 if/switch 替换为对本类的调用；
 * 本类自身行为已通过 {@code StatusWhitelistTest} 锁定，回归即测。
 */
public final class StatusWhitelists {

    private StatusWhitelists() {}

    // ---- 业务状态 ----
    private static final Set<String> PLOT_STATUS =
            Set.of("空闲", "占用", "维护中");

    private static final Set<String> WORKER_STATUS =
            Set.of("在职", "停用", "离职");

    private static final Set<String> PRODUCT_STATUS =
            Set.of("上架中", "已下架");

    private static final Set<String> APPROVAL_FLOW_STATUS =
            Set.of("启用", "停用");

    private static final Set<String> BUSINESS_TYPE =
            Set.of("farming", "adoption", "member", "refund");

    // ---- 长度上限 ----
    /** flow_steps JSON 字段长度上限。超出直接拒绝，避免存储/渲染被攻击者撑爆。 */
    public static final int FLOW_STEPS_JSON_MAX_LEN = 2000;

    /** 必须是数组形态的 JSON；以空白开头/结尾亦允许。 */
    private static final Pattern FLOW_STEPS_JSON_PATTERN =
            Pattern.compile("^\\s*\\[.*\\]\\s*$", Pattern.DOTALL);

    // ---------------- 校验方法 ----------------

    public static boolean isValidPlotStatus(String s) {
        return s != null && PLOT_STATUS.contains(s);
    }

    public static boolean isValidWorkerStatus(String s) {
        return s != null && WORKER_STATUS.contains(s);
    }

    public static boolean isValidProductStatus(String s) {
        return s != null && PRODUCT_STATUS.contains(s);
    }

    public static boolean isValidApprovalFlowStatus(String s) {
        return s != null && APPROVAL_FLOW_STATUS.contains(s);
    }

    public static boolean isValidBusinessType(String s) {
        return s != null && BUSINESS_TYPE.contains(s);
    }

    /**
     * flow_steps JSON 必须是 [...] 形态且不超过 {@link #FLOW_STEPS_JSON_MAX_LEN} 字符。
     * 真正的 JSON 解析留给业务层，本方法只做轻量闸门。
     */
    public static boolean isValidFlowStepsJson(String s) {
        if (s == null) return false;
        if (s.length() > FLOW_STEPS_JSON_MAX_LEN) return false;
        return FLOW_STEPS_JSON_PATTERN.matcher(s).matches();
    }
}