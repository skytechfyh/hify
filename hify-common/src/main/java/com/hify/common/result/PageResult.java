package com.hify.common.result;

import lombok.Getter;

import java.util.List;

/**
 * 分页数据载体，作为 Result 的 data 字段使用：{@code Result<PageResult<T>>}
 * 与 Result 无继承关系，符合 CLAUDE.md 接口规范。
 */
@Getter
public class PageResult<T> {

    private final List<T> list;
    private final long total;
    private final int page;
    private final int pageSize;

    private PageResult(List<T> list, long total, int page, int pageSize) {
        this.list = list;
        this.total = total;
        this.page = page;
        this.pageSize = pageSize;
    }

    public static <T> PageResult<T> of(List<T> list, long total, int page, int pageSize) {
        return new PageResult<>(list, total, page, pageSize);
    }
}
