<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/views/common/taglib.jsp"%>
<html>
<head><title>Sửa tài khoản</title></head>
<body>
<nav aria-label="breadcrumb">
    <ol class="breadcrumb">
        <li class="breadcrumb-item"><a href="<c:url value='/admin'/>">Dashboard</a></li>
        <li class="breadcrumb-item"><a href="<c:url value='/admin/users/searchpaginated'/>">User</a></li>
        <li class="breadcrumb-item active">Sửa #${userForm.id}</li>
    </ol>
</nav>
<div class="card">
    <div class="card-header py-3 fw-semibold"><i class="bi bi-pencil-square text-primary"></i> Sửa tài khoản
        <span class="text-secondary fw-normal">(ID: ${userForm.id})</span></div>
    <div class="card-body p-4">
        <jsp:include page="/WEB-INF/views/common/alert.jsp" />
        <form:form action="${pageContext.request.contextPath}/admin/users/save" method="post" modelAttribute="userForm">
            <%@ include file="_form.jsp"%>
            <hr>
            <div class="d-flex gap-2">
                <button type="submit" class="btn btn-brand"><i class="bi bi-save"></i> Cập nhật</button>
                <a href="<c:url value='/admin/users/searchpaginated'/>" class="btn btn-light">Quay lại</a>
            </div>
        </form:form>
    </div>
</div>
</body>
</html>
