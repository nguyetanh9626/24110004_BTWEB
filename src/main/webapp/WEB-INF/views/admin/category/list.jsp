<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/views/common/taglib.jsp"%>
<html>
<head><title>Quản lý Category</title></head>
<body>
<div class="card">
    <div class="card-header py-3 d-flex flex-column flex-md-row gap-3 justify-content-between align-items-md-center">
        <!-- Tìm kiếm (giữ nguyên page size hiện tại) -->
        <form action="<c:url value='/admin/categories/searchpaginated'/>" method="get" class="d-flex gap-2 flex-grow-1" style="max-width:520px">
            <input type="hidden" name="size" value="${categoryPage.size}">
            <div class="input-group">
                <span class="input-group-text bg-white"><i class="bi bi-search"></i></span>
                <input type="text" name="name" id="name" class="form-control" value="<c:out value='${name}'/>"
                       placeholder="Nhập từ khóa để tìm">
            </div>
            <button class="btn btn-brand text-nowrap">Search</button>
            <c:if test="${not empty name}">
                <a class="btn btn-light text-nowrap" href="<c:url value='/admin/categories/searchpaginated?size=${categoryPage.size}'/>">Xóa lọc</a>
            </c:if>
        </form>
        <a href="<c:url value='/admin/categories/add'/>" class="btn btn-success text-nowrap"><i class="bi bi-plus-lg"></i> Add category</a>
    </div>
    <div class="card-body">
        <jsp:include page="/WEB-INF/views/common/alert.jsp" />

        <c:if test="${not empty name}">
            <p class="text-secondary small">Kết quả tìm kiếm cho "<strong><c:out value="${name}" /></strong>":
                ${categoryPage.totalElements} bản ghi</p>
        </c:if>

        <c:if test="${!categoryPage.hasContent()}">
            <div class="text-center text-secondary py-5">
                <i class="bi bi-inbox fs-1 d-block mb-2"></i>
                No Category<c:if test="${not empty name}"> — không tìm thấy Category phù hợp với từ khóa "<c:out value="${name}" />"</c:if>.
            </div>
        </c:if>

        <c:if test="${categoryPage.hasContent()}">
            <div class="table-responsive">
                <table class="table table-hover align-middle">
                    <thead>
                    <tr>
                        <th>STT</th>
                        <th>Images</th>
                        <th>Category name</th>
                        <th>Mô tả</th>
                        <th>Status</th>
                        <th class="text-end">Action</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${categoryPage.content}" var="cate" varStatus="STT">
                        <tr>
                            <td class="text-secondary">${categoryPage.number * categoryPage.size + STT.index + 1}</td>
                            <td>
                                <c:choose>
                                    <c:when test="${not empty cate.imageUrl}"><img class="thumb" src="<c:url value='${cate.imageUrl}'/>" alt="<c:out value='${cate.name}'/>"></c:when>
                                    <c:otherwise><span class="thumb-empty"><i class="bi bi-image"></i></span></c:otherwise>
                                </c:choose>
                            </td>
                            <td class="fw-semibold"><c:out value="${cate.name}" /><div class="small text-secondary fw-normal">ID: ${cate.id}</div></td>
                            <td class="small text-secondary" style="max-width:280px"><c:out value="${cate.description}" /></td>
                            <td>
                                <span class="badge rounded-pill ${cate.status ? 'text-bg-success' : 'text-bg-secondary'}">${cate.status ? 'Hoạt động' : 'Ẩn'}</span>
                            </td>
                            <td class="text-end text-nowrap">
                                <a href="<c:url value='/admin/categories/edit/${cate.id}'/>" class="btn btn-sm btn-outline-primary"><i class="bi bi-pencil"></i> Sửa</a>
                                <form action="<c:url value='/admin/categories/delete/${cate.id}'/>" method="post" class="d-inline"
                                      data-confirm="Bạn có chắc muốn xóa Category &quot;${fn:escapeXml(cate.name)}&quot;?">
                                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />
                                    <input type="hidden" name="name" value="<c:out value='${name}'/>">
                                    <input type="hidden" name="page" value="${categoryPage.number + 1}">
                                    <input type="hidden" name="size" value="${categoryPage.size}">
                                    <button type="submit" class="btn btn-sm btn-outline-danger"><i class="bi bi-trash"></i> Xóa</button>
                                </form>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </c:if>

        <!-- ===== Phân trang ===== -->
        <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-3 mt-3">
            <div class="d-flex align-items-center gap-3 flex-wrap">
                <!-- Chọn page size: giữ từ khóa tìm kiếm bằng input ẩn -->
                <form action="<c:url value='/admin/categories/searchpaginated'/>" method="get" class="d-flex align-items-center gap-2">
                    <input type="hidden" name="name" value="<c:out value='${name}'/>">
                    <label for="size" class="small text-secondary text-nowrap">Page size:</label>
                    <select name="size" id="size" class="form-select form-select-sm" style="width:auto" onchange="this.form.submit()">
                        <c:forEach items="${pageSizes}" var="s">
                            <option ${categoryPage.size == s ? 'selected' : ''} value="${s}">${s}</option>
                        </c:forEach>
                    </select>
                </form>
                <span class="small text-secondary">
                    Trang <strong>${categoryPage.totalPages == 0 ? 0 : categoryPage.number + 1}</strong> / <strong>${categoryPage.totalPages}</strong>
                    &middot; Tổng ${categoryPage.totalElements} bản ghi
                </span>
            </div>

            <c:if test="${categoryPage.totalPages > 0}">
                <nav aria-label="Phân trang Category">
                    <ul class="pagination pagination-sm mb-0">
                        <c:url var="prevUrl" value="/admin/categories/searchpaginated">
                            <c:param name="name" value="${name}" />
                            <c:param name="size" value="${categoryPage.size}" />
                            <c:param name="page" value="${categoryPage.number}" />
                        </c:url>
                        <li class="page-item ${categoryPage.first ? 'disabled' : ''}">
                            <a class="page-link" href="${categoryPage.first ? '#' : prevUrl}">&laquo; Previous</a>
                        </li>

                        <c:forEach items="${pageNumbers}" var="pageNumber">
                            <c:if test="${categoryPage.totalPages >= 1}">
                                <li class="${pageNumber == categoryPage.number + 1 ? 'page-item active' : 'page-item'}">
                                    <c:url var="pageUrl" value="/admin/categories/searchpaginated">
                                        <c:param name="name" value="${name}" />
                                        <c:param name="size" value="${categoryPage.size}" />
                                        <c:param name="page" value="${pageNumber}" />
                                    </c:url>
                                    <a class="page-link" href="${pageUrl}">${pageNumber}</a>
                                </li>
                            </c:if>
                        </c:forEach>

                        <c:url var="nextUrl" value="/admin/categories/searchpaginated">
                            <c:param name="name" value="${name}" />
                            <c:param name="size" value="${categoryPage.size}" />
                            <c:param name="page" value="${categoryPage.number + 2}" />
                        </c:url>
                        <li class="page-item ${categoryPage.last ? 'disabled' : ''}">
                            <a class="page-link" href="${categoryPage.last ? '#' : nextUrl}">Next &raquo;</a>
                        </li>
                    </ul>
                </nav>
            </c:if>
        </div>
    </div>
</div>
</body>
</html>
