<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/views/common/taglib.jsp"%>
<html>
<head><title>Hồ sơ cá nhân</title></head>
<body>
<div class="row justify-content-center">
    <div class="col-lg-7">
        <h1 class="h4 fw-bold mb-3">Hồ sơ cá nhân</h1>
        <jsp:include page="/WEB-INF/views/common/alert.jsp" />
        <div class="card">
            <div class="card-body p-4">
                <div class="row g-3 mb-3">
                    <div class="col-sm-6">
                        <label class="form-label">Tên đăng nhập</label>
                        <input class="form-control" value="<c:out value='${currentUser.username}'/>" disabled>
                    </div>
                    <div class="col-sm-6">
                        <label class="form-label">Email</label>
                        <input class="form-control" value="<c:out value='${currentUser.email}'/>" disabled>
                    </div>
                    <div class="col-12">
                        <label class="form-label">Quyền</label>
                        <div><span class="badge ${currentUser.admin ? 'text-bg-danger' : 'text-bg-primary'}">${currentUser.role.name}</span>
                            <small class="text-secondary ms-2">Quyền chỉ ADMIN mới có thể thay đổi.</small></div>
                    </div>
                </div>
                <hr>
                <form:form action="${pageContext.request.contextPath}/profile" method="post" modelAttribute="profileForm">
                    <div class="mb-3">
                        <label for="fullName" class="form-label">Họ và tên <span class="text-danger">*</span></label>
                        <form:input path="fullName" cssClass="form-control" cssErrorClass="form-control is-invalid" />
                        <form:errors path="fullName" cssClass="invalid-feedback" element="div" />
                    </div>
                    <p class="small text-secondary mb-2">Đổi mật khẩu (để trống nếu không đổi)</p>
                    <div class="mb-3">
                        <label for="currentPassword" class="form-label">Mật khẩu hiện tại</label>
                        <form:password path="currentPassword" cssClass="form-control" cssErrorClass="form-control is-invalid" />
                        <form:errors path="currentPassword" cssClass="invalid-feedback" element="div" />
                    </div>
                    <div class="row g-3 mb-4">
                        <div class="col-sm-6">
                            <label for="newPassword" class="form-label">Mật khẩu mới</label>
                            <form:password path="newPassword" cssClass="form-control" cssErrorClass="form-control is-invalid" />
                            <form:errors path="newPassword" cssClass="invalid-feedback" element="div" />
                        </div>
                        <div class="col-sm-6">
                            <label for="confirmPassword" class="form-label">Nhập lại mật khẩu mới</label>
                            <form:password path="confirmPassword" cssClass="form-control" cssErrorClass="form-control is-invalid" />
                            <form:errors path="confirmPassword" cssClass="invalid-feedback" element="div" />
                        </div>
                    </div>
                    <button class="btn btn-brand"><i class="bi bi-save"></i> Lưu thay đổi</button>
                </form:form>
            </div>
        </div>
    </div>
</div>
</body>
</html>
