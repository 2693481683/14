package com.supermarket.controller;

import com.supermarket.common.Result;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.Map;

@Api(tags = "测试接口")
@RestController
@RequestMapping("/test")
public class TestController {

    @ApiOperation("健康检查")
    @GetMapping("/health")
    public Result<Map<String, Object>> health() {
        Map<String, Object> result = new HashMap<>();
        result.put("status", "UP");
        result.put("timestamp", LocalDateTime.now());
        result.put("message", "超市管理系统服务运行正常");
        return Result.success(result);
    }

    @ApiOperation("项目信息")
    @GetMapping("/info")
    public Result<Map<String, Object>> info() {
        Map<String, Object> result = new HashMap<>();
        result.put("projectName", "超市管理系统");
        result.put("version", "1.0.0");
        result.put("framework", "Spring Boot 2.7.18");
        result.put("database", "MySQL 8.0");
        result.put("orm", "MyBatis-Plus 3.5.3.1");
        result.put("frontend", "Vue 3");
        result.put("modules", new String[]{
                "商品管理模块",
                "采购管理模块",
                "库存管理模块",
                "销售管理模块",
                "预算管理模块",
                "巡检管理模块",
                "待办提醒机制"
        });
        return Result.success(result);
    }
}
