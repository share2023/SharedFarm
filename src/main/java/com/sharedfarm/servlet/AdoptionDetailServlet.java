package com.sharedfarm.servlet;

import com.sharedfarm.dao.AdoptionDao;
import com.sharedfarm.dao.AdoptionProgressReportDao;
import com.sharedfarm.dao.AdoptionTaskDao;
import com.sharedfarm.entity.AdoptionProgressReport;
import com.sharedfarm.entity.AdoptionRecord;
import com.sharedfarm.entity.AdoptionTaskNode;
import com.sharedfarm.util.RoleUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/farming/adoption/detail")
public class AdoptionDetailServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private AdoptionDao adoptionDao = new AdoptionDao();
    private AdoptionTaskDao taskDao = new AdoptionTaskDao();
    private AdoptionProgressReportDao reportDao = new AdoptionProgressReportDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html;charset=UTF-8");

        try {
            String idStr = req.getParameter("id");
            if (idStr == null || idStr.trim().isEmpty()) {
                throw new IllegalArgumentException("请指定认养记录ID");
            }
            int recordId = Integer.parseInt(idStr);

            AdoptionRecord record = adoptionDao.getRecordById(recordId);
            if (record == null) {
                throw new IllegalArgumentException("认养记录不存在");
            }

            // IDOR 防护：只有认养人本人、admin、superadmin 可以查看
            HttpSession session = req.getSession();
            Object memberIdObj = session.getAttribute("memberId");
            int sessionMemberId = (memberIdObj instanceof Integer) ? (Integer) memberIdObj : 0;
            String role = (String) session.getAttribute("role");
            if (record.getMemberId() != sessionMemberId && !RoleUtil.isAdminOrAbove(role)) {
                resp.sendError(HttpServletResponse.SC_FORBIDDEN, "无权查看他人认养记录");
                return;
            }

            List<AdoptionTaskNode> taskList = taskDao.getTasksByAdoptionRecordId(recordId);

            Map<AdoptionTaskNode, List<AdoptionProgressReport>> taskReportMap = new LinkedHashMap<>();
            int completedCount = 0;
            for (AdoptionTaskNode task : taskList) {
                List<AdoptionProgressReport> reports = reportDao.getReportsByTaskId(task.getTaskId());
                taskReportMap.put(task, reports);
                if ("已完成".equals(task.getStatus())) {
                    completedCount++;
                }
            }

            req.setAttribute("record", record);
            req.setAttribute("taskReportMap", taskReportMap);
            req.setAttribute("totalTasks", taskList.size());
            req.setAttribute("completedTasks", completedCount);

            req.getRequestDispatcher("/views/farming/adoption_detail.jsp").forward(req, resp);
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载认养进度失败", e);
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
