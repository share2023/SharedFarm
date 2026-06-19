package com.sharedfarm.filter;

import com.sharedfarm.util.ApiResponse;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * 全局错误处理 Filter — 兜底捕获 servlet/filter 链上未处理的异常。
 *
 * <p>行为：</p>
 * <ol>
 *   <li>把异常写入 SEVERE 日志（含 stack trace）</li>
 *   <li>若响应已被业务代码 setStatus / sendError / committed，<b>不</b>覆写
 *       （否则会触发 IllegalStateException 或覆盖业务自定义状态码）</li>
 *   <li>否则设置 HTTP 500 + Content-Type: application/json;charset=UTF-8，
 *       写入 {@link ApiResponse} JSON 响应体</li>
 * </ol>
 *
 * <p>为什么不直接 forward error.jsp？很多异常发生在 filter 链早期，
 * forward 可能因 dispatcher 已设过 header 失败；JSON 响应更稳妥且利于客户端解析。
 * 老的 JSP 错误页（web.xml error-page）仍保留作为浏览器侧回退。</p>
 */
@WebFilter("/*")
public class GlobalErrorFilter implements Filter {

    private static final Logger LOG = Logger.getLogger(GlobalErrorFilter.class.getName());

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;
        try {
            chain.doFilter(request, response);
        } catch (Throwable t) {
            handle(req, resp, t);
        }
    }

    private void handle(HttpServletRequest req, HttpServletResponse resp, Throwable t)
            throws IOException, ServletException {
        LOG.log(Level.SEVERE, "[GlobalErrorFilter] Unhandled exception on "
                + req.getMethod() + " " + req.getRequestURI(), t);

        if (resp.isCommitted()) {
            // 响应已提交（业务已 setStatus / 写了 body），不能再写状态码或改 content type
            // 只能把 stack trace 写到日志，客户端会看到半截响应
            return;
        }

        // 清掉任何已设置的 header，避免 IllegalStateException
        resp.reset();

        resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        resp.setContentType("application/json;charset=UTF-8");
        resp.setCharacterEncoding("UTF-8");

        ApiResponse body = ApiResponse.fail(
            ApiResponse.CODE_SERVER_ERROR,
            "服务器内部错误，请稍后重试");
        resp.getWriter().write(body.toJson());
        resp.getWriter().flush();
    }

    @Override
    public void destroy() {
    }
}
