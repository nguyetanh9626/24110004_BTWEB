<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/views/common/taglib.jsp"%>
<html>
<head><title>Thêm Category</title></head>
<body>
<nav aria-label="breadcrumb">
    <ol class="breadcrumb">
        <li class="breadcrumb-item"><a href="<c:url value='/admin'/>">Dashboard</a></li>
        <li class="breadcrumb-item"><a href="<c:url value='/admin/categories/searchpaginated'/>">Category</a></li>
        <li class="breadcrumb-item active">Thêm mới</li>
    </ol>
</nav>
<div class="card">
    <div class="card-header py-3 fw-semibold"><i class="bi bi-plus-circle text-success"></i> Thêm Category mới</div>
    <div class="card-body p-4">
        <jsp:include page="/WEB-INF/views/common/alert.jsp" />
        <form:form action="${pageContext.request.contextPath}/admin/categories/save" method="post"
                   modelAttribute="category" enctype="multipart/form-data">
            <%@ include file="_form.jsp"%>
            <hr>
            <div class="d-flex gap-2">
                <button type="submit" class="btn btn-brand"><i class="bi bi-save"></i> Lưu</button>
                <a href="<c:url value='/admin/categories/searchpaginated'/>" class="btn btn-light">Quay lại</a>
            </div>
        </form:form>
    </div>
</div>
</body>
</html>
