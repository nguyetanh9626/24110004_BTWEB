<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/views/common/taglib.jsp"%>
<%-- Trang đăng nhập: được loại trừ khỏi SiteMesh (/login*) nên tự có layout riêng --%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Đăng nhập | JSP Management</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="<c:url value='/static/css/app.css'/>" rel="stylesheet">
</head>
<body class="auth-bg">
<div class="container d-flex align-items-center justify-content-center py-5" style="min-height:100vh">
    <div class="auth-card">
        <div class="text-center mb-4">
            <a href="<c:url value='/'/>" class="auth-logo text-decoration-none mb-3"><i class="bi bi-grid-1x2-fill"></i></a>
            <h1 class="h3 fw-bold mb-1">Đăng nhập</h1>
            <p class="text-secondary mb-0">Chào mừng bạn quay lại hệ thống quản lý</p>
        </div>
        <div class="card p-4 p-md-5">
            <c:if test="${param.error != null}">
                <div class="alert alert-danger d-flex gap-2 align-items-center"><i class="bi bi-x-circle-fill"></i>
                    Tên đăng nhập/email hoặc mật khẩu không đúng.</div>
            </c:if>
            <c:if test="${param.disabled != null}">
                <div class="alert alert-warning d-flex gap-2 align-items-center"><i class="bi bi-lock-fill"></i>
                    Tài khoản của bạn đã bị khóa. Vui lòng liên hệ quản trị viên.</div>
            </c:if>
            <c:if test="${param.logout != null}">
                <div class="alert alert-success d-flex gap-2 align-items-center"><i class="bi bi-check-circle-fill"></i>
                    Bạn đã đăng xuất thành công.</div>
            </c:if>
            <c:if test="${message != null}">
                <div class="alert alert-success d-flex gap-2 align-items-center"><i class="bi bi-check-circle-fill"></i>
                    <c:out value="${message}" /></div>
            </c:if>

            <form action="<c:url value='/login'/>" method="post" novalidate>
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />
                <div class="mb-3">
                    <label for="username" class="form-label">Tên đăng nhập hoặc Email</label>
                    <div class="input-group">
                        <span class="input-group-text bg-white"><i class="bi bi-person"></i></span>
                        <input type="text" class="form-control" id="username" name="username" required autofocus
                               value="<c:out value='${registeredUsername}'/>" placeholder="vd: admin hoặc admin@example.com">
                    </div>
                </div>
                <div class="mb-4">
                    <label for="password" class="form-label">Mật khẩu</label>
                    <div class="input-group">
                        <span class="input-group-text bg-white"><i class="bi bi-key"></i></span>
                        <input type="password" class="form-control" id="password" name="password" required placeholder="••••••••">
                    </div>
                </div>
                <button type="submit" class="btn btn-brand w-100 py-2 fw-semibold">
                    <i class="bi bi-box-arrow-in-right"></i> Đăng nhập
                </button>
            </form>
            <p class="text-center text-secondary mt-4 mb-0">
                Chưa có tài khoản? <a href="<c:url value='/register'/>" class="text-brand fw-semibold text-decoration-none">Đăng ký ngay</a>
            </p>
        </div>
        <p class="text-center small text-secondary mt-3">
            <a href="<c:url value='/'/>" class="text-secondary"><i class="bi bi-arrow-left"></i> Về trang chủ</a>
        </p>
    </div>
</div>
<script src="<c:url value='/static/js/app.js'/>"></script>
</body>
</html>
