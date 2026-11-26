<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/views/common/taglib.jsp"%>
<%-- Trang đăng ký: được loại trừ khỏi SiteMesh (/register*) --%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Đăng ký | JSP Management</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="<c:url value='/static/css/app.css'/>" rel="stylesheet">
</head>
<body class="auth-bg">
<div class="container d-flex align-items-center justify-content-center py-5" style="min-height:100vh">
    <div class="auth-card" style="max-width:520px">
        <div class="text-center mb-4">
            <a href="<c:url value='/'/>" class="auth-logo text-decoration-none mb-3"><i class="bi bi-person-plus-fill"></i></a>
            <h1 class="h3 fw-bold mb-1">Tạo tài khoản</h1>
            <p class="text-secondary mb-0">Tài khoản mới sẽ có quyền <span class="badge text-bg-primary">USER</span></p>
        </div>
        <div class="card p-4 p-md-5">
            <form:form action="${pageContext.request.contextPath}/register" method="post" modelAttribute="registerForm" novalidate="novalidate">
                <form:errors element="div" cssClass="alert alert-danger" />
                <div class="mb-3">
                    <label for="fullName" class="form-label">Họ và tên <span class="text-danger">*</span></label>
                    <form:input path="fullName" cssClass="form-control" cssErrorClass="form-control is-invalid" placeholder="Nguyễn Văn A" />
                    <form:errors path="fullName" cssClass="invalid-feedback" element="div" />
                </div>
                <div class="mb-3">
                    <label for="username" class="form-label">Tên đăng nhập <span class="text-danger">*</span></label>
                    <form:input path="username" cssClass="form-control" cssErrorClass="form-control is-invalid" placeholder="nguyenvana" />
                    <form:errors path="username" cssClass="invalid-feedback" element="div" />
                </div>
                <div class="mb-3">
                    <label for="email" class="form-label">Email <span class="text-danger">*</span></label>
                    <form:input path="email" type="email" cssClass="form-control" cssErrorClass="form-control is-invalid" placeholder="ban@example.com" />
                    <form:errors path="email" cssClass="invalid-feedback" element="div" />
                </div>
                <div class="row g-3 mb-4">
                    <div class="col-sm-6">
                        <label for="password" class="form-label">Mật khẩu <span class="text-danger">*</span></label>
                        <form:password path="password" cssClass="form-control" cssErrorClass="form-control is-invalid" placeholder="Tối thiểu 6 ký tự" />
                        <form:errors path="password" cssClass="invalid-feedback" element="div" />
                    </div>
                    <div class="col-sm-6">
                        <label for="confirmPassword" class="form-label">Nhập lại mật khẩu <span class="text-danger">*</span></label>
                        <form:password path="confirmPassword" cssClass="form-control" cssErrorClass="form-control is-invalid" />
                        <form:errors path="confirmPassword" cssClass="invalid-feedback" element="div" />
                    </div>
                </div>
                <button type="submit" class="btn btn-brand w-100 py-2 fw-semibold"><i class="bi bi-person-check"></i> Đăng ký</button>
            </form:form>
            <p class="text-center text-secondary mt-4 mb-0">
                Đã có tài khoản? <a href="<c:url value='/login'/>" class="text-brand fw-semibold text-decoration-none">Đăng nhập</a>
            </p>
        </div>
    </div>
</div>
<script src="<c:url value='/static/js/app.js'/>"></script>
</body>
</html>
