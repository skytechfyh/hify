package com.hify;

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

// 主类置于根包 com.hify，@SpringBootApplication 的组件扫描自动覆盖所有子模块
// @MapperScan 使用 ** 通配符，扫描所有模块的 mapper 包
@SpringBootApplication
@MapperScan("com.hify.**.mapper")
public class HifyApplication {

    public static void main(String[] args) {
        SpringApplication.run(HifyApplication.class, args);
    }
}
