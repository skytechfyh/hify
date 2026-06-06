package com.hify.demo.controller;

import com.hify.common.result.PageResult;
import com.hify.common.result.Result;
import com.hify.demo.dto.DemoItemCreateReq;
import com.hify.demo.dto.DemoItemResp;
import com.hify.demo.dto.DemoItemUpdateReq;
import com.hify.demo.service.DemoItemService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/demo-items")
@RequiredArgsConstructor
public class DemoItemController {

    private final DemoItemService demoItemService;

    @GetMapping
    public Result<PageResult<DemoItemResp>> list(
            @RequestParam(required = false) Integer page,
            @RequestParam(required = false) Integer pageSize) {
        return Result.ok(demoItemService.list(page, pageSize));
    }

    @GetMapping("/{id}")
    public Result<DemoItemResp> getById(@PathVariable Long id) {
        return Result.ok(demoItemService.getById(id));
    }

    @PostMapping
    public Result<DemoItemResp> create(@Valid @RequestBody DemoItemCreateReq req) {
        return Result.ok(demoItemService.create(req));
    }

    @PutMapping("/{id}")
    public Result<DemoItemResp> update(@PathVariable Long id,
                                       @Valid @RequestBody DemoItemUpdateReq req) {
        return Result.ok(demoItemService.update(id, req));
    }

    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        demoItemService.delete(id);
        return Result.ok();
    }
}
