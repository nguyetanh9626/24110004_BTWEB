<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/views/common/taglib.jsp"%>
<html>
<head><title>Dashboard</title></head>
<body>
<p class="text-secondary">Xin chào <strong><c:out value="${currentUser.fullName}" /></strong>, đây là tổng quan hệ thống.</p>

<div class="row g-3 mb-4">
    <div class="col-sm-6 col-xl-3">
        <div class="card stat-card"><div class="card-body d-flex align-items-center gap-3">
            <span class="icon bg-primary-subtle text-primary"><i class="bi bi-tags"></i></span>
            <div><div class="text-secondary small">Tổng Category</div><div class="h4 fw-bold mb-0">${totalCategories}</div></div>
        </div></div>
    </div>
    <div class="col-sm-6 col-xl-3">
        <div class="card stat-card"><div class="card-body d-flex align-items-center gap-3">
            <span class="icon bg-success-subtle text-success"><i class="bi bi-check2-circle"></i></span>
            <div><div class="text-secondary small">Category hoạt động</div><div class="h4 fw-bold mb-0">${activeCategories}</div></div>
        </div></div>
    </div>
    <div class="col-sm-6 col-xl-3">
        <div class="card stat-card"><div class="card-body d-flex align-items-center gap-3">
            <span class="icon bg-info-subtle text-info"><i class="bi bi-people"></i></span>
            <div><div class="text-secondary small">Tổng tài khoản</div><div class="h4 fw-bold mb-0">${totalUsers}</div></div>
        </div></div>
    </div>
    <div class="col-sm-6 col-xl-3">
        <div class="card stat-card"><div class="card-body d-flex align-items-center gap-3">
            <span class="icon bg-danger-subtle text-danger"><i class="bi bi-shield-lock"></i></span>
            <div><div class="text-secondary small">Tài khoản ADMIN</div><div class="h4 fw-bold mb-0">${totalAdmins}</div></div>
        </div></div>
    </div>
</div>

<div class="row g-4">
    <div class="col-xl-6">
        <div class="card h-100">
            <div class="card-header py-3 d-flex justify-content-between align-items-center">
                <span class="fw-semibold">Category mới nhất</span>
                <a class="btn btn-sm btn-brand" href="<c:url value='/admin/categories/add'/>"><i class="bi bi-plus-lg"></i> Thêm</a>
            </div>
            <ul class="list-group list-group-flush">
                <c:forEach items="${latestCategories}" var="cate">
                    <li class="list-group-item d-flex align-items-center gap-3">
                        <c:choose>
                            <c:when test="${not empty cate.imageUrl}"><img class="thumb" src="<c:url value='${cate.imageUrl}'/>" alt=""></c:when>
                            <c:otherwise><span class="thumb-empty"><i class="bi bi-image"></i></span></c:otherwise>
                        </c:choose>
                        <span class="flex-grow-1"><c:out value="${cate.name}" /></span>
                        <span class="badge ${cate.status ? 'text-bg-success' : 'text-bg-secondary'}">${cate.status ? 'Hoạt động' : 'Ẩn'}</span>
                    </li>
                </c:forEach>
            </ul>
        </div>
    </div>
    <div class="col-xl-6">
        <div class="card h-100">
            <div class="card-header py-3 d-flex justify-content-between align-items-center">
                <span class="fw-semibold">Tài khoản mới nhất</span>
                <a class="btn btn-sm btn-brand" href="<c:url value='/admin/users/add'/>"><i class="bi bi-plus-lg"></i> Thêm</a>
            </div>
            <ul class="list-group list-group-flush">
                <c:forEach items="${latestUsers}" var="u">
                    <li class="list-group-item d-flex align-items-center gap-3">
                        <span class="avatar">${fn:toUpperCase(fn:substring(u.username, 0, 1))}</span>
                        <span class="flex-grow-1"><c:out value="${u.fullName}" /><br><small class="text-secondary">@<c:out value="${u.username}" /></small></span>
                        <span class="badge ${u.admin ? 'text-bg-danger' : 'text-bg-primary'}">${u.role.name}</span>
                    </li>
                </c:forEach>
            </ul>
        </div>
    </div>
</div>
</body>
</html>
