<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/views/common/taglib.jsp"%>
<html>
<head><title>Danh mục</title></head>
<body>
<div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3 mb-4">
    <div>
        <h1 class="h4 fw-bold mb-0">Danh mục sản phẩm</h1>
        <small class="text-secondary">Chỉ hiển thị danh mục đang hoạt động (chế độ chỉ xem)</small>
    </div>
    <form action="<c:url value='/categories'/>" method="get" class="d-flex gap-2">
        <input type="hidden" name="size" value="${categoryPage.size}">
        <input type="text" name="name" class="form-control" value="<c:out value='${name}'/>" placeholder="Nhập từ khóa để tìm">
        <button class="btn btn-brand text-nowrap"><i class="bi bi-search"></i> Search</button>
    </form>
</div>

<c:if test="${!categoryPage.hasContent()}">
    <div class="alert alert-light border text-center py-4">
        <i class="bi bi-inbox fs-2 d-block mb-2 text-secondary"></i>
        Không tìm thấy danh mục nào<c:if test="${not empty name}"> phù hợp với từ khóa "<strong><c:out value="${name}" /></strong>"</c:if>.
    </div>
</c:if>

<c:if test="${categoryPage.hasContent()}">
    <div class="row row-cols-1 row-cols-sm-2 row-cols-lg-3 g-3 mb-4">
        <c:forEach items="${categoryPage.content}" var="cate">
            <div class="col">
                <div class="card h-100">
                    <div class="card-body d-flex gap-3 align-items-center">
                        <c:choose>
                            <c:when test="${not empty cate.imageUrl}"><img class="thumb" style="width:72px;height:72px" src="<c:url value='${cate.imageUrl}'/>" alt=""></c:when>
                            <c:otherwise><span class="thumb-empty" style="width:72px;height:72px"><i class="bi bi-image"></i></span></c:otherwise>
                        </c:choose>
                        <div>
                            <h2 class="h6 fw-bold mb-1"><c:out value="${cate.name}" /></h2>
                            <p class="small text-secondary mb-0"><c:out value="${cate.description}" /></p>
                        </div>
                    </div>
                </div>
            </div>
        </c:forEach>
    </div>

    <c:if test="${categoryPage.totalPages > 1}">
        <nav class="d-flex justify-content-between align-items-center">
            <small class="text-secondary">Trang ${categoryPage.number + 1} / ${categoryPage.totalPages}</small>
            <ul class="pagination mb-0">
                <c:forEach items="${pageNumbers}" var="pageNumber">
                    <li class="${pageNumber == categoryPage.number + 1 ? 'page-item active' : 'page-item'}">
                        <c:url var="pageUrl" value="/categories">
                            <c:param name="name" value="${name}" />
                            <c:param name="size" value="${categoryPage.size}" />
                            <c:param name="page" value="${pageNumber}" />
                        </c:url>
                        <a class="page-link" href="${pageUrl}">${pageNumber}</a>
                    </li>
                </c:forEach>
            </ul>
        </nav>
    </c:if>
</c:if>
</body>
</html>
