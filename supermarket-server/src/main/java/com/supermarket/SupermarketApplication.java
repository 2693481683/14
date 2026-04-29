package com.supermarket;

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.scheduling.annotation.EnableScheduling;

@SpringBootApplication
@EnableScheduling
@MapperScan("com.supermarket.mapper")
public class SupermarketApplication {

    public static void main(String[] args) {
        SpringApplication.run(SupermarketApplication.class, args);
        System.out.println("==================================================");
        System.out.println("   超市管理系统启动成功！");
        System.out.println("   API文档地址: http://localhost:8080/api/doc.html");
        System.out.println("   Druid监控地址: http://localhost:8080/api/druid");
        System.out.println("==================================================");
    }
}
