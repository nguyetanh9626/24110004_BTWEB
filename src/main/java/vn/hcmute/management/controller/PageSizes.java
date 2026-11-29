package vn.hcmute.management.controller;

import java.util.List;

/** Các lựa chọn số bản ghi mỗi trang: 3, 5, 10, 15, 20. */
final class PageSizes {

    static final List<Integer> OPTIONS = List.of(3, 5, 10, 15, 20);

    private PageSizes() {
    }

    /**
     * Chỉ chấp nhận đúng các giá trị 3, 5, 10, 15, 20.
     * Giá trị khác (vd size=7, size=0, size=100000) được thay bằng giá trị mặc định của trang.
     */
    static int normalize(Integer size, int defaultSize) {
        return size != null && OPTIONS.contains(size) ? size : defaultSize;
    }

    /** Số trang (bắt đầu từ 1): null, 0 hoặc số âm đều quy về trang 1. */
    static int normalizePage(Integer page) {
        return page == null || page < 1 ? 1 : page;
    }
}
