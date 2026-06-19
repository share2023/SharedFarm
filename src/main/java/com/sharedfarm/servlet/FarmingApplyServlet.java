package com.sharedfarm.servlet;

import com.sharedfarm.dao.*;
import com.sharedfarm.entity.*;
import com.sharedfarm.util.DBUtil;
import com.sharedfarm.util.TransactionTemplate;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.math.BigDecimal;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Date;
import java.util.List;
import java.util.UUID;

@WebServlet("/farming/apply")
public class FarmingApplyServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private PlotDao plotDao = new PlotDao();
    private CropDao cropDao = new CropDao();
    private FarmingRecordDao recordDao = new FarmingRecordDao();
    private FarmingCropDetailDao detailDao = new FarmingCropDetailDao();
    private PaymentTransactionDao paymentTransactionDao = new PaymentTransactionDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html;charset=UTF-8");

        try {
            String plotIdStr = req.getParameter("plotId");
            if (plotIdStr == null || plotIdStr.trim().isEmpty()) {
                resp.sendRedirect(req.getContextPath() + "/farming/plots");
                return;
            }
            int plotId = Integer.parseInt(plotIdStr);
            Plot plot = plotDao.getPlotById(plotId);
            if (plot == null) {
                resp.sendError(HttpServletResponse.SC_NOT_FOUND, "地块不存在");
                return;
            }
            if (!"空闲".equals(plot.getStatus())) {
                req.setAttribute("errorMsg", "该地块当前不可申请（状态：" + plot.getStatus() + "）");
                req.getRequestDispatcher("/views/common/error.jsp").forward(req, resp);
                return;
            }
            List<Crop> cropList = cropDao.getAllCrops();
            req.setAttribute("plot", plot);
            req.setAttribute("cropList", cropList);
            req.getRequestDispatcher("/views/farming/farming_apply.jsp").forward(req, resp);
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载申请页面失败", e);
            req.setAttribute("errorMsg", "操作失败，请稍后重试");
            req.getRequestDispatcher("/views/common/error.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html;charset=UTF-8");

        HttpSession session = req.getSession();
        Object memberIdObj = session.getAttribute("memberId");
        if (memberIdObj == null) {
            resp.sendRedirect(req.getContextPath() + "/member/login");
            return;
        }
        int memberId = (Integer) memberIdObj;

        String action = req.getParameter("action");
        // 取消申请
        if ("cancel".equals(action)) {
            String recordIdStr = req.getParameter("recordId");
            if (recordIdStr == null || recordIdStr.trim().isEmpty()) {
                resp.sendRedirect(req.getContextPath() + "/farming/records");
                return;
            }
            int recordId = Integer.parseInt(recordIdStr);
            try {
                // 用 TransactionTemplate 包装事务：
                // 获取记录 -> 校验 ownership/status -> 更新为"已取消" -> 释放 reserved 占位
                final int fRecordId = recordId;
                final int fMemberId = memberId;
                // 0 = 校验失败/不允许；1 = 成功
                int cancelOutcome = TransactionTemplate.execute(conn -> {
                    FarmingRecord rec = recordDao.getRecordById(fRecordId, conn);
                    if (rec == null || rec.getMemberId() != fMemberId) {
                        return 0; // 抛 IllegalState 会被全局回滚，但此处我们用 0 表示"无权"
                    }
                    if (!"待审批".equals(rec.getApprovalStatus())) {
                        return -1; // 状态不允许
                    }
                    // 不再调用 updatePlotStatus 释放地块——申请期间 plot.status 一直为"空闲"
                    recordDao.updateApprovalStatus(conn, fRecordId, "已取消");
                    // 释放 reserved 占位标志（#14 修复）
                    recordDao.clearReservedIfFinal(conn, fRecordId);
                    return 1;
                });

                if (cancelOutcome == 0) {
                    resp.sendError(HttpServletResponse.SC_FORBIDDEN, "无权取消此申请");
                    return;
                }
                if (cancelOutcome == -1) {
                    req.getSession().setAttribute("errorMsg", "当前状态不允许取消");
                    resp.sendRedirect(req.getContextPath() + "/farming/records");
                    return;
                }
                req.getSession().setAttribute("flashMsg", "申请已取消");
                resp.sendRedirect(req.getContextPath() + "/farming/records");
            } catch (Exception e) {
                java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "取消申请失败", e);
                req.setAttribute("errorMsg", "操作失败，请稍后重试");
                resp.sendRedirect(req.getContextPath() + "/farming/records");
            }
            return;
        }

        try {
            // 解析表单参数
            String plotIdStr = req.getParameter("plotId");
            if (plotIdStr == null || plotIdStr.trim().isEmpty()) throw new IllegalArgumentException("地块ID不能为空");
            int plotId = Integer.parseInt(plotIdStr);
            String farmingMode = req.getParameter("farmingMode");
            String startDateStr = req.getParameter("startDate");
            String endDateStr = req.getParameter("endDate");
            String depositStr = req.getParameter("deposit");
            BigDecimal deposit;
            try {
                deposit = (depositStr != null && !depositStr.trim().isEmpty())
                        ? new BigDecimal(depositStr) : BigDecimal.ZERO;
            } catch (NumberFormatException nfe) {
                throw new IllegalArgumentException("押金必须为有效数字");
            }
            if (deposit.compareTo(BigDecimal.ZERO) < 0) {
                throw new IllegalArgumentException("押金不能为负数");
            }
            String[] cropIds = req.getParameterValues("cropIds");
            String[] areas = req.getParameterValues("areas");

            // 数组长度一致校验
            if ((cropIds == null && areas != null) || (cropIds != null && areas == null)) {
                throw new IllegalArgumentException("作物与面积参数不匹配");
            }
            if (cropIds != null && areas != null && cropIds.length != areas.length) {
                throw new IllegalArgumentException("作物数量与面积数量不一致");
            }

            if (startDateStr == null || startDateStr.trim().isEmpty()) throw new IllegalArgumentException("开始日期不能为空");
            if (endDateStr == null || endDateStr.trim().isEmpty()) throw new IllegalArgumentException("结束日期不能为空");
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
            Date startDate;
            Date endDate;
            try {
                startDate = sdf.parse(startDateStr);
                endDate = sdf.parse(endDateStr);
            } catch (java.text.ParseException pe) {
                throw new IllegalArgumentException("日期格式不正确，应为 yyyy-MM-dd");
            }
            if (endDate.before(startDate)) {
                throw new IllegalArgumentException("结束日期不能早于开始日期");
            }
            // #21 修复：开始日期不能早于今天（当天 0 点）
            Calendar calToday = Calendar.getInstance();
            calToday.set(Calendar.HOUR_OF_DAY, 0);
            calToday.set(Calendar.MINUTE, 0);
            calToday.set(Calendar.SECOND, 0);
            calToday.set(Calendar.MILLISECOND, 0);
            Date today = calToday.getTime();
            if (startDate.before(today)) {
                throw new IllegalArgumentException("开始日期不能早于今天");
            }

            // 生成协议编号
            String agreementNo = "SF-" + System.currentTimeMillis() + "-" + UUID.randomUUID().toString().substring(0, 8);

            // 获取完整地块信息
            Plot plot = plotDao.getPlotById(plotId);
            if (plot == null) {
                throw new IllegalArgumentException("地块不存在");
            }

            // #22 修复：押金不能超过地块租金
            if (deposit.compareTo(plot.getRentPrice()) > 0) {
                throw new IllegalArgumentException("押金不能超过地块租金");
            }

            // 业务规则：同一地块已有"待审批"的耕种申请时，禁止并发申请（#14 修复）。
            // 用应用层锁 + 数据库预检双层防护；FarmingRecordDao.addRecord 写入时同时设 reserved='已申请' 标志。
            synchronized ("farming-plot-lock-" + plotId) {
                // 用 TransactionTemplate 包装申请事务：
                // 预检 -> 插主表 -> 插明细 -> 写押金流水 -> commit
                final String fFarmingMode = farmingMode;
                final BigDecimal fDeposit = deposit;
                final Date fStartDate = startDate;
                final Date fEndDate = endDate;
                final String fAgreementNo = agreementNo;
                final Plot fPlot = plot;
                final String[] fCropIds = cropIds;
                final String[] fAreas = areas;
                final int fMemberId = memberId;
                final int fPlotId = plotId;
                // 返回新插入的 recordId，-1 = 已有待审批
                int newRecordId = TransactionTemplate.execute(conn -> {
                    if (recordDao.existsPendingForPlot(conn, fPlotId)) {
                        return -1;
                    }
                    // 1. 插入耕种记录主表
                    FarmingRecord record = new FarmingRecord();
                    record.setMemberId(fMemberId);
                    record.setPlotId(fPlotId);
                    record.setFarmingMode(fFarmingMode);
                    record.setDeposit(fDeposit);
                    record.setStartDate(fStartDate);
                    record.setEndDate(fEndDate);
                    record.setAgreementNo(fAgreementNo);
                    int rid = recordDao.addRecord(record, conn);

                    // 2. 插入每条作物明细
                    if (fCropIds != null) {
                        for (int i = 0; i < fCropIds.length; i++) {
                            if (fCropIds[i] == null || fCropIds[i].trim().isEmpty()) continue;
                            int cropId = Integer.parseInt(fCropIds[i]);
                            String areaStr = (fAreas != null && i < fAreas.length) ? fAreas[i] : null;
                            if (areaStr == null || areaStr.trim().isEmpty()) continue;
                            double plantArea;
                            try {
                                plantArea = Double.parseDouble(areaStr);
                            } catch (NumberFormatException nfe) {
                                throw new IllegalArgumentException("种植面积必须为有效数字");
                            }
                            if (plantArea <= 0) {
                                throw new IllegalArgumentException("种植面积必须大于0");
                            }
                            // #22 修复：单作物种植面积不能超过地块总面积
                            if (fPlot != null && plantArea > fPlot.getArea()) {
                                throw new IllegalArgumentException("种植面积不能超过地块总面积");
                            }

                            FarmingCropDetail detail = new FarmingCropDetail();
                            detail.setRecordId(rid);
                            detail.setCropId(cropId);
                            detail.setPlantArea(plantArea);
                            detail.setSowDate(fStartDate);
                            // 预计采收日期简单计算为结束日期（实际应根据作物生长周期）
                            detail.setExpectedHarvestDate(fEndDate);
                            detailDao.addDetail(detail, conn);
                        }
                    }

                    // 3. 不再立即占用地块——plot.status 在 admin 审批通过前保持"空闲"
                    // 移除 tryOccupyPlot，避免在申请提交阶段就锁死地块

                    // 4. 写入押金支付流水（同事务，commit 后才落库）
                    PaymentTransaction pt = new PaymentTransaction();
                    pt.setOrderId(rid);                            // order_id 列复用为业务外键
                    pt.setMemberId(fMemberId);
                    pt.setType("deposit");
                    pt.setAmount(fDeposit);
                    pt.setPaymentMethod(null);
                    pt.setStatus("待支付");
                    pt.setRemark("FARMING_DEPOSIT:" + rid);        // 业务类型标记
                    paymentTransactionDao.insert(conn, pt);

                    return rid;
                });

                if (newRecordId == -1) {
                    req.setAttribute("errorMsg", "该地块已有待审批的耕种申请，请等待处理完成");
                    req.getRequestDispatcher("/views/farming/farming_apply.jsp").forward(req, resp);
                    return;
                }

                // 重新查询完整记录用于确认展示
                FarmingRecord savedRecord = recordDao.getRecordById(newRecordId);
                List<FarmingCropDetail> savedDetails = detailDao.getDetailsByRecordId(newRecordId);

                req.setAttribute("record", savedRecord);
                req.setAttribute("plot", plot);
                req.setAttribute("details", savedDetails);
                req.setAttribute("successMsg", "耕种申请已提交，待管理员审批");

                req.getRequestDispatcher("/views/farming/farming_confirm.jsp").forward(req, resp);
            } // end synchronized farming-plot-lock

        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "提交耕种申请失败", e);
            req.setAttribute("errorMsg", "操作失败，请稍后重试");
            req.getRequestDispatcher("/views/common/error.jsp").forward(req, resp);
        }
    }
}
