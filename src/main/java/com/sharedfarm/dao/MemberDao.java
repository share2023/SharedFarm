package com.sharedfarm.dao;

import com.sharedfarm.entity.Member;
import com.sharedfarm.util.DBUtil;
import com.sharedfarm.util.SeedPlaceholder;
import org.mindrot.jbcrypt.BCrypt;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class MemberDao {

    public int register(Member m) throws SQLException {
        String role = (m.getRole() == null || m.getRole().isEmpty()) ? "member" : m.getRole();
        String status = (m.getApprovalStatus() == null || m.getApprovalStatus().isEmpty())
                ? "待实名" : m.getApprovalStatus();
        String sql = "INSERT INTO member (username, password, real_name, id_card, phone, role, approval_status, created_at) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, GETDATE())";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, m.getUsername());
            ps.setString(2, BCrypt.hashpw(m.getPasswordHash(), BCrypt.gensalt()));
            ps.setString(3, m.getRealName());
            ps.setString(4, m.getIdCard());
            ps.setString(5, m.getPhone());
            ps.setString(6, role);
            ps.setString(7, status);
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) return rs.getInt(1);
            }
        }
        throw new SQLException("注册失败，无法获取自增主键");
    }

    public Member login(String username, String passwordHash) throws SQLException {
        String sql = "SELECT member_id, username, password, real_name, id_card, phone, role, approval_status, created_at " +
                     "FROM member WHERE username = ? AND (is_deleted = 0 OR is_deleted IS NULL)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    String storedPwd = rs.getString("password");
                    // 种子占位符账号：dev_seed.sql / migration_test_users.sql 写入的占位符，
                    // 不能直接登录，必须由本地 bootstrap 流程用真实 BCrypt 哈希覆盖后才能登录。
                    // 提前返回 null（与"账号不存在 / 密码错误"等价），避免 BCrypt 校验抛异常污染日志。
                    if (SeedPlaceholder.isPlaceholder(storedPwd)) {
                        java.util.logging.Logger.getLogger(getClass().getName())
                            .log(java.util.logging.Level.WARNING,
                                "检测到种子占位符账号 username={0}，拒绝登录；请通过本地 bootstrap 流程设置真实密码",
                                username);
                        return null;
                    }
                    // 迁移：数据库存明文旧密码时，自动升级为 BCrypt
                    if (storedPwd.startsWith("$2a$") || storedPwd.startsWith("$2b$")) {
                        if (BCrypt.checkpw(passwordHash, storedPwd)) {
                            return mapMember(rs);
                        }
                    } else {
                        // 明文旧密码：校验通过后升级为 BCrypt
                        if (storedPwd.equals(passwordHash)) {
                            updatePassword(mapMember(rs).getMemberId(), BCrypt.hashpw(passwordHash, BCrypt.gensalt()));
                            return mapMember(rs);
                        }
                    }
                }
            }
        }
        return null;
    }

    public Member getMemberById(int memberId) throws SQLException {
        String sql = "SELECT member_id, username, password, real_name, id_card, phone, role, approval_status, created_at " +
                     "FROM member WHERE member_id = ? AND (is_deleted = 0 OR is_deleted IS NULL)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, memberId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapMember(rs);
            }
        }
        return null;
    }

    public List<Member> getPendingMembers() throws SQLException {
        List<Member> list = new ArrayList<>();
        String sql = "SELECT member_id, username, password, real_name, id_card, phone, role, approval_status, created_at " +
                     "FROM member " +
                     "WHERE approval_status = N'待实名' AND ISNULL(is_deleted, 0) = 0 " +
                     "ORDER BY created_at DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapMember(rs));
            }
        }
        return list;
    }

    public List<Member> getAllMembers(int offset, int limit) throws SQLException {
        List<Member> list = new ArrayList<>();
        String sql = "SELECT member_id, username, password, real_name, id_card, phone, role, approval_status, created_at " +
                     "FROM member WHERE ISNULL(is_deleted, 0) = 0 ORDER BY created_at DESC " +
                     "OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, offset);
            ps.setInt(2, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapMember(rs));
                }
            }
        }
        return list;
    }

    public List<Member> getAllMembers() throws SQLException {
        return getAllMembers(0, 1000);
    }

    public void updateProfile(Member m) throws SQLException {
        String sql = "UPDATE member SET real_name = ?, id_card = ?, phone = ? WHERE member_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, m.getRealName());
            ps.setString(2, m.getIdCard());
            ps.setString(3, m.getPhone());
            ps.setInt(4, m.getMemberId());
            ps.executeUpdate();
        }
    }

    public void updatePassword(int memberId, String passwordOrHash) throws SQLException {
        String stored;
        if (passwordOrHash != null
                && (passwordOrHash.startsWith("$2a$") || passwordOrHash.startsWith("$2b$"))) {
            stored = passwordOrHash;
        } else {
            stored = BCrypt.hashpw(passwordOrHash, BCrypt.gensalt());
        }
        String sql = "UPDATE member SET password = ? WHERE member_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, stored);
            ps.setInt(2, memberId);
            ps.executeUpdate();
        }
    }

    public boolean checkPassword(int memberId, String rawPassword) throws SQLException {
        if (rawPassword == null) return false;
        String sql = "SELECT password FROM member WHERE member_id = ? AND (is_deleted = 0 OR is_deleted IS NULL)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, memberId);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) return false;
                String storedPwd = rs.getString("password");
                if (storedPwd == null) return false;
                if (storedPwd.startsWith("$2a$") || storedPwd.startsWith("$2b$")) {
                    return BCrypt.checkpw(rawPassword, storedPwd);
                }
                return storedPwd.equals(rawPassword);
            }
        }
    }

    /**
     * 仅允许从"待实名"状态切换到已实名或已拒绝（SQL 内 WHERE 限定 approval_status = N'待实名'），
     * 避免并发/重复审批覆盖；返回受影响行数，0 表示已被其他管理员审批/状态已变更。
     */
    public int approveMember(int memberId, int approverId, String status) throws SQLException {
        // 仅允许从"待实名"状态切换到已实名或已拒绝，避免并发/重复审批覆盖
        String sql = "UPDATE member SET approval_status = ?, approved_by = ?, approved_at = GETDATE() " +
                     "WHERE member_id = ? AND ISNULL(is_deleted, 0) = 0 AND approval_status = N'待实名'";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, approverId);
            ps.setInt(3, memberId);
            return ps.executeUpdate();
        }
    }

    public void deleteMember(int memberId) throws SQLException {
        String sql = "DELETE FROM member WHERE member_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, memberId);
            ps.executeUpdate();
        }
    }

    /**
     * 软删会员（注销）：写入 deleted_by 用于审计追溯谁执行了注销操作。
     * @param memberId   被注销的会员 ID
     * @param operatorId 执行注销操作的管理员/本人 ID（admin 操作为 adminId；用户自注销为本人 memberId）
     */
    public void softDeleteMember(int memberId, int operatorId) throws SQLException {
        String sql = "UPDATE member SET is_deleted = 1, deleted_at = GETDATE(), deleted_by = ? " +
                     "WHERE member_id = ? AND ISNULL(is_deleted, 0) = 0";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, operatorId);
            ps.setInt(2, memberId);
            ps.executeUpdate();
        }
    }

    public void restoreMember(int memberId) throws SQLException {
        String sql = "UPDATE member SET is_deleted = 0, deleted_at = NULL WHERE member_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, memberId);
            ps.executeUpdate();
        }
    }

    public boolean isUsernameTaken(String username) throws SQLException {
        String sql = "SELECT COUNT(*) FROM member WHERE username = ? AND ISNULL(is_deleted, 0) = 0";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1) > 0;
            }
        }
        return false;
    }

    private Member mapMember(ResultSet rs) throws SQLException {
        Member m = new Member();
        m.setMemberId(rs.getInt("member_id"));
        m.setUsername(rs.getString("username"));
        m.setPasswordHash(rs.getString("password"));
        m.setRealName(rs.getString("real_name"));
        m.setIdCard(rs.getString("id_card"));
        m.setPhone(rs.getString("phone"));
        m.setRole(rs.getString("role"));
        m.setApprovalStatus(rs.getString("approval_status"));
        m.setCreatedAt(rs.getTimestamp("created_at"));
        // is_disabled 字段由 SQL migration 后期加入，列可能不存在
        try {
            m.setIsDisabled(rs.getBoolean("is_disabled"));
        } catch (SQLException ignored) {
            m.setIsDisabled(false);
        }
        // #72 积分字段（数据库迁移后才存在）
        try {
            m.setPoints(rs.getInt("points"));
        } catch (SQLException ignored) {
            m.setPoints(0);
        }
        return m;
    }

    /**
     * #72 给会员加积分（1元=1分）。在外部事务中调用。
     * points 列不存在时（未迁移）静默忽略。
     */
    public void addPoints(Connection conn, int memberId, int points) throws SQLException {
        if (points <= 0) return;
        try (PreparedStatement ps = conn.prepareStatement(
                "UPDATE member SET points = ISNULL(points, 0) + ? WHERE member_id = ?")) {
            ps.setInt(1, points);
            ps.setInt(2, memberId);
            ps.executeUpdate();
        } catch (SQLException e) {
            String msg = e.getMessage();
            if (msg != null && (msg.contains("Invalid column name") || msg.contains("points"))) {
                java.util.logging.Logger.getLogger(getClass().getName())
                    .log(java.util.logging.Level.INFO, "member.points 不存在，跳过加积分");
                return;
            }
            throw e;
        }
    }

    public int countAllMembers() throws SQLException {
        String sql = "SELECT COUNT(*) FROM member WHERE is_deleted = 0 OR is_deleted IS NULL";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        }
        return 0;
    }

    /**
     * 按角色统计有效会员数（用于 superadmin 唯一性校验等场景）。
     * @param role 角色名：admin / superadmin / member / worker / caretaker
     * @return 该角色下未删除的会员数
     */
    public int countByRole(String role) throws SQLException {
        String sql = "SELECT COUNT(*) FROM member WHERE role = ? AND ISNULL(is_deleted, 0) = 0";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, role);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        }
        return 0;
    }

    public List<Member> getAdminsAndSuperAdmins() throws SQLException {
        List<Member> list = new ArrayList<>();
        String sql = "SELECT member_id, username, password, real_name, id_card, phone, role, approval_status, created_at, is_disabled " +
                     "FROM member WHERE role IN ('admin', 'superadmin') AND ISNULL(is_deleted, 0) = 0 ORDER BY created_at DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapMember(rs));
            }
        }
        return list;
    }

    /**
     * #55: admin 审批列表要展示会员姓名/手机后 4 位。轻量查询避免拉整张表。
     * @return Member with memberId/memberName(实际为real_name)/phone；不存在则返回 null
     */
    public Member getNameAndPhoneById(int memberId) throws SQLException {
        String sql = "SELECT member_id, real_name, phone FROM member WHERE member_id = ? AND ISNULL(is_deleted, 0) = 0";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, memberId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Member m = new Member();
                    m.setMemberId(rs.getInt("member_id"));
                    m.setRealName(rs.getString("real_name"));
                    m.setPhone(rs.getString("phone"));
                    return m;
                }
            }
        }
        return null;
    }
}