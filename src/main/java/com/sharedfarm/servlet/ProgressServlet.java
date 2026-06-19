package com.sharedfarm.servlet;

import com.sharedfarm.dao.FarmingRecordDao;
import com.sharedfarm.dao.ProgressReportDao;
import com.sharedfarm.dao.TaskNodeDao;
import com.sharedfarm.entity.FarmingRecord;
import com.sharedfarm.entity.ProgressReport;
import com.sharedfarm.entity.TaskNode;
import com.sharedfarm.util.RoleUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/farming/progress")
public class ProgressServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private FarmingRecordDao farmingRecordDao = new FarmingRecordDao();
    private TaskNodeDao taskNodeDao = new TaskNodeDao();
    private ProgressReportDao progressReportDao = new ProgressReportDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html;charset=UTF-8");

        try {
            String recordIdStr = req.getParameter("recordId");
            if (recordIdStr == null || recordIdStr.trim().isEmpty()) {
                throw new IllegalArgumentException("请指定耕种记录ID");
            }
            int recordId = Integer.parseInt(recordIdStr);

            FarmingRecord record = farmingRecordDao.getRecordById(recordId);
            if (record == null) {
                throw new IllegalArgumentException("耕种记录不存在");
            }

            // IDOR 防护：只有申请人本人、admin、superadmin 可以查看
            HttpSession session = req.getSession();
            Object memberIdObj = session.getAttribute("memberId");
            int sessionMemberId = (memberIdObj instanceof Integer) ? (Integer) memberIdObj : 0;
            String role = (String) session.getAttribute("role");
            if (record.getMemberId() != sessionMemberId && !RoleUtil.isAdminOrAbove(role)) {
                resp.sendError(HttpServletResponse.SC_FORBIDDEN, "无权查看他人耕种进度");
                return;
            }

            List<TaskNode> taskList = taskNodeDao.getTasksByRecordId(recordId);

            Map<TaskNode, List<ProgressReport>> taskReportMap = new LinkedHashMap<>();
            int completedCount = 0;
            for (TaskNode task : taskList) {
                List<ProgressReport> reports = progressReportDao.getReportsByTaskId(task.getTaskId());
                taskReportMap.put(task, reports);
                if ("已完成".equals(task.getStatus())) {
                    completedCount++;
                }
            }

            req.setAttribute("record", record);
            req.setAttribute("taskReportMap", taskReportMap);
            req.setAttribute("totalTasks", taskList.size());
            req.setAttribute("completedTasks", completedCount);

            req.getRequestDispatcher("/views/farming/progress.jsp").forward(req, resp);
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载进度失败", e);
            req.setAttribute("errorMsg", "操作失败，请稍后重试");
            req.getRequestDispatcher("/views/common/error.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        doGet(req, resp);
    }
}
