package com.hify.demo.service;

import com.hify.common.result.PageResult;
import com.hify.demo.dto.DemoItemCreateReq;
import com.hify.demo.dto.DemoItemResp;
import com.hify.demo.dto.DemoItemUpdateReq;

public interface DemoItemService {

    PageResult<DemoItemResp> list(Integer page, Integer pageSize);

    DemoItemResp getById(Long id);

    DemoItemResp create(DemoItemCreateReq req);

    DemoItemResp update(Long id, DemoItemUpdateReq req);

    void delete(Long id);
}
