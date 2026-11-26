<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/views/common/taglib.jsp"%>
<c:set var="uri" value="${currentUri}" />
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title><sitemesh:write property="title" /> | Quản trị</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="<c:url value='/static/css/app.css'/>" rel="stylesheet">
    <sitemesh:write property="head" />
</head>
<body>
<div class="admin-wrapper">
    <!-- ===== SIDEBAR ===== -->
    <aside class="admin-sidebar p-3 d-flex flex-column">
        <a href="<c:url value='/admin'/>" class="brand d-flex align-items-center gap-2 px-2 py-2 mb-3">
            <span class="auth-logo" style="width:36px;height:36px;font-size:1rem"><i class="bi bi-shield-lock"></i></span>
            Admin Panel
        </a>
        <div class="section-title px-2 mb-2">Quản trị</div>
        <nav class="nav flex-column">
            <a class="nav-link ${uri == '/admin' || uri == '/admin/' || uri == '/admin/dashboard' ? 'active' : ''}" href="<c:url value='/admin'/>">
                <i class="bi bi-speedometer2"></i> Dashboard
            </a>
            <a class="nav-link ${fn:startsWith(uri, '/admin/categories') ? 'active' : ''}" href="<c:url value='/admin/categories/searchpaginated'/>">
                <i class="bi bi-tags"></i> Quản lý Category
            </a>
            <a class="nav-link ${fn:startsWith(uri, '/admin/users') ? 'active' : ''}" href="<c:url value='/admin/users/searchpaginated'/>">
                <i class="bi bi-people"></i> Quản lý User
            </a>
        </nav>
        <div class="section-title px-2 mt-4 mb-2">Khác</div>
        <nav class="nav flex-column">
            <a class="nav-link" href="<c:url value='/'/>"><i class="bi bi-globe2"></i> Xem trang người dùng</a>
            <form action="<c:url value='/logout'/>" method="post" class="m-0">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />
                <button type="submit" class="nav-link w-100 border-0 bg-transparent text-start">
                    <i class="bi bi-box-arrow-right"></i> Đăng xuất
                </button>
            </form>
        </nav>
        <div class="mt-auto small text-secondary px-2 pt-4">Spring Boot 4 &middot; JSP &middot; SiteMesh 3</div>
    </aside>

    <div class="admin-content">
        <!-- ===== HEADER ===== -->
        <header class="admin-topbar px-3 px-lg-4 py-2 d-flex align-items-center justify-content-between">
            <div class="d-flex align-items-center gap-2">
                <!-- Menu thu gọn cho màn hình nhỏ -->
                <div class="dropdown d-lg-none">
                    <button class="btn btn-light" data-bs-toggle="dropdown" aria-label="Menu"><i class="bi bi-list"></i></button>
                    <ul class="dropdown-menu shadow border-0">
                        <li><a class="dropdown-item" href="<c:url value='/admin'/>"><i class="bi bi-speedometer2"></i> Dashboard</a></li>
                        <li><a class="dropdown-item" href="<c:url value='/admin/categories/searchpaginated'/>"><i class="bi bi-tags"></i> Quản lý Category</a></li>
                        <li><a class="dropdown-item" href="<c:url value='/admin/users/searchpaginated'/>"><i class="bi bi-people"></i> Quản lý User</a></li>
                    </ul>
                </div>
                <h1 class="h5 mb-0 fw-semibold"><sitemesh:write property="title" /></h1>
            </div>
            <div class="dropdown">
                <a class="d-flex align-items-center gap-2 text-decoration-none text-dark dropdown-toggle" href="#" data-bs-toggle="dropdown">
                    <span class="avatar">${fn:toUpperCase(fn:substring(currentUser.username, 0, 1))}</span>
                    <span class="d-none d-sm-inline"><c:out value="${currentUser.fullName}" /></span>
                    <span class="badge text-bg-danger">ADMIN</span>
                </a>
                <ul class="dropdown-menu dropdown-menu-end shadow border-0">
                    <li><a class="dropdown-item" href="<c:url value='/profile'/>"><i class="bi bi-person-gear"></i> Hồ sơ cá nhân</a></li>
                    <li><hr class="dropdown-divider"></li>
                    <li>
                        <form action="<c:url value='/logout'/>" method="post" class="m-0">
                            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />
                            <button type="submit" class="dropdown-item text-danger"><i class="bi bi-box-arrow-right"></i> Đăng xuất</button>
                        </form>
                    </li>
                </ul>
            </div>
        </header>

        <!-- ===== NỘI DUNG CHÍNH ===== -->
        <main class="admin-main p-3 p-lg-4">
            <sitemesh:write property="body" />
        </main>

        <!-- ===== FOOTER ===== -->
        <footer class="px-4 py-3 small text-secondary border-top bg-white">
            &copy; 2026 SpringBoot JSP Management &middot; Trang quản trị
        </footer>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/confirm-modal.jsp" />
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="<c:url value='/static/js/app.js'/>"></script>
</body>
</html>
