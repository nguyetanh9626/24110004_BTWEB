<%@ page pageEncoding="UTF-8"%>
<%-- Phần form dùng chung cho add.jsp và edit.jsp (include tĩnh bên trong <form:form>) --%>
<form:hidden path="id" />
<div class="row g-3">
    <div class="col-md-6">
        <label for="fullName" class="form-label">Họ và tên <span class="text-danger">*</span></label>
        <form:input path="fullName" cssClass="form-control" cssErrorClass="form-control is-invalid" />
        <form:errors path="fullName" cssClass="invalid-feedback" element="div" />
    </div>
    <div class="col-md-6">
        <label for="username" class="form-label">Tên đăng nhập <span class="text-danger">*</span></label>
        <form:input path="username" cssClass="form-control" cssErrorClass="form-control is-invalid" />
        <form:errors path="username" cssClass="invalid-feedback" element="div" />
    </div>
    <div class="col-md-6">
        <label for="email" class="form-label">Email <span class="text-danger">*</span></label>
        <form:input path="email" type="email" cssClass="form-control" cssErrorClass="form-control is-invalid" />
        <form:errors path="email" cssClass="invalid-feedback" element="div" />
    </div>
    <div class="col-md-3">
        <label for="roleName" class="form-label">Quyền <span class="text-danger">*</span></label>
        <form:select path="roleName" cssClass="form-select" cssErrorClass="form-select is-invalid">
            <c:forEach items="${roles}" var="r">
                <form:option value="${r.name}">${r.name}</form:option>
            </c:forEach>
        </form:select>
        <form:errors path="roleName" cssClass="invalid-feedback" element="div" />
    </div>
    <div class="col-md-3">
        <label class="form-label d-block">Trạng thái</label>
        <div class="form-check form-switch mt-2">
            <form:checkbox path="enabled" cssClass="form-check-input" id="enabled" />
            <label class="form-check-label" for="enabled">Hoạt động</label>
        </div>
    </div>
    <div class="col-md-6">
        <label for="password" class="form-label">Mật khẩu
            <c:choose>
                <c:when test="${userForm.id == null}"><span class="text-danger">*</span></c:when>
                <c:otherwise><small class="text-secondary fw-normal">(để trống nếu giữ nguyên)</small></c:otherwise>
            </c:choose>
        </label>
        <form:password path="password" cssClass="form-control" cssErrorClass="form-control is-invalid" autocomplete="new-password" />
        <form:errors path="password" cssClass="invalid-feedback" element="div" />
    </div>
    <div class="col-md-6">
        <label for="confirmPassword" class="form-label">Nhập lại mật khẩu</label>
        <form:password path="confirmPassword" cssClass="form-control" cssErrorClass="form-control is-invalid" autocomplete="new-password" />
        <form:errors path="confirmPassword" cssClass="invalid-feedback" element="div" />
    </div>
</div>
