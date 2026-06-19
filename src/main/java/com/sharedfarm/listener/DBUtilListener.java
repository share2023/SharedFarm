package com.sharedfarm.listener;

import com.sharedfarm.util.DBUtil;
import jakarta.servlet.ServletContext;
import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;

@WebListener
public class DBUtilListener implements ServletContextListener {

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        ServletContext ctx = sce.getServletContext();
        DBUtil.init(ctx);
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        DBUtil.close();
    }
}