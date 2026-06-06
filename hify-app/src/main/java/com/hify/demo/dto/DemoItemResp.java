package com.hify.demo.dto;

import com.hify.demo.entity.DemoItem;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

@Getter
@Setter
public class DemoItemResp {

    private Long id;
    private String name;
    private Integer status;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    public static DemoItemResp from(DemoItem item) {
        DemoItemResp resp = new DemoItemResp();
        resp.setId(item.getId());
        resp.setName(item.getName());
        resp.setStatus(item.getStatus());
        resp.setCreatedAt(item.getCreatedAt());
        resp.setUpdatedAt(item.getUpdatedAt());
        return resp;
    }
}
