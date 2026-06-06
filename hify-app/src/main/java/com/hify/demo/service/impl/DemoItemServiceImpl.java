package com.hify.demo.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.hify.common.exception.BizException;
import com.hify.common.exception.ErrorCode;
import com.hify.common.result.PageResult;
import com.hify.common.util.PageHelper;
import com.hify.demo.dto.DemoItemCreateReq;
import com.hify.demo.dto.DemoItemResp;
import com.hify.demo.dto.DemoItemUpdateReq;
import com.hify.demo.entity.DemoItem;
import com.hify.demo.mapper.DemoItemMapper;
import com.hify.demo.service.DemoItemService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class DemoItemServiceImpl implements DemoItemService {

    private final DemoItemMapper demoItemMapper;

    @Override
    public PageResult<DemoItemResp> list(Integer page, Integer pageSize) {
        Page<DemoItem> pageParam = PageHelper.toPage(page, pageSize);
        Page<DemoItem> result = demoItemMapper.selectPage(pageParam,
                new LambdaQueryWrapper<DemoItem>().orderByDesc(DemoItem::getId));
        return PageHelper.toPageResult(result.convert(DemoItemResp::from));
    }

    @Override
    public DemoItemResp getById(Long id) {
        DemoItem item = demoItemMapper.selectById(id);
        if (item == null) {
            throw new BizException(ErrorCode.NOT_FOUND);
        }
        return DemoItemResp.from(item);
    }

    @Override
    public DemoItemResp create(DemoItemCreateReq req) {
        DemoItem item = new DemoItem();
        item.setName(req.getName());
        item.setStatus(req.getStatus());
        demoItemMapper.insert(item);
        return DemoItemResp.from(item);
    }

    @Override
    public DemoItemResp update(Long id, DemoItemUpdateReq req) {
        DemoItem item = demoItemMapper.selectById(id);
        if (item == null) {
            throw new BizException(ErrorCode.NOT_FOUND);
        }
        item.setName(req.getName());
        item.setStatus(req.getStatus());
        demoItemMapper.updateById(item);
        return DemoItemResp.from(item);
    }

    @Override
    public void delete(Long id) {
        if (demoItemMapper.selectById(id) == null) {
            throw new BizException(ErrorCode.NOT_FOUND);
        }
        demoItemMapper.deleteById(id);
    }
}
