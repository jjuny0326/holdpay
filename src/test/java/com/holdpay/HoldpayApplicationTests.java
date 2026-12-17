package com.holdpay;

import com.holdpay.global.config.TestcontainersConfig;
import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;

@SpringBootTest
@Import(TestcontainersConfig.class)
class HoldpayApplicationTests {

    @Test
    void contextLoads() {
    }

}
