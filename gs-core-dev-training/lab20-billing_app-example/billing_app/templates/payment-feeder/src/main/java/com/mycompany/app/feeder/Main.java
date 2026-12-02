/*
 * Copyright (c) 2008-2016, GigaSpaces Technologies, Inc. All Rights Reserved.
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 * http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

package com.mycompany.app.feeder;

import org.openspaces.core.GigaSpace;
import org.openspaces.core.GigaSpaceConfigurer;
import org.openspaces.core.space.SpaceProxyConfigurer;
import org.openspaces.core.transaction.manager.DistributedJiniTxManagerConfigurer;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.*;


import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.ImportResource;
import org.springframework.context.annotation.PropertySource;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.annotation.EnableTransactionManagement;

@ImportResource({"META-INF/spring/pu.xml"})
@Configuration
@EnableTransactionManagement
@PropertySource("classpath:application.properties")
// Spring Boot 4 class name. excludeName is used because spring-boot-security is not a dependency of this project.
@SpringBootApplication(
        excludeName = {"org.springframework.boot.security.autoconfigure.SecurityAutoConfiguration"}
)
public class Main {

    @Value("${space.name}")
    private String spaceName;

    @Value("${space.group}")
    private String group;

    @Value("${space.manager}")
    private String locators;


    // for Space proxy
    @Bean("transactionManager")
    PlatformTransactionManager transactionManager() throws Exception {
        return new DistributedJiniTxManagerConfigurer().transactionManager();
    }

    @Bean("gigaSpace")
    @DependsOn("transactionManager")
    public GigaSpace gigaSpace() throws Exception {
        PlatformTransactionManager ptm = transactionManager();
        SpaceProxyConfigurer configurer = new SpaceProxyConfigurer(spaceName)
                .lookupLocators(locators).lookupGroups(group);

        return new GigaSpaceConfigurer(configurer).transactionManager(ptm).gigaSpace();
    }


    // for account creation
    @Bean("userFeeder")
    @DependsOn("gigaSpace")
    public UserFeeder userFeeder() { return new UserFeeder(); }

    @Bean("merchantFeeder")
    @DependsOn("gigaSpace")
    public MerchantFeeder merchantFeeder() { return new MerchantFeeder(); }


    // for payment feeder
    @Bean("paymentFeeder")
    @DependsOn({"userFeeder","merchantFeeder"})
    public PaymentFeeder paymentFeeder() { return new PaymentFeeder(); }

    @Bean("paymentFeederGenerator")
    @DependsOn("paymentFeeder")
    public PaymentFeederGenerator paymentFeederGenerator() { return new PaymentFeederGenerator(); }

    public static void main(String[] args) {
        SpringApplication app = new SpringApplication(Main.class);
        app.run(args);
    }
}
