package vn.hcmute.management.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;

import jakarta.servlet.DispatcherType;
import vn.hcmute.management.security.LoginFailureHandler;
import vn.hcmute.management.security.RoleBasedSuccessHandler;

@Configuration
@EnableWebSecurity
@EnableMethodSecurity // bật @PreAuthorize để kiểm tra quyền ở tầng backend (controller)
public class SecurityConfig {

    @Bean
    PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    @Bean
    SecurityFilterChain securityFilterChain(HttpSecurity http,
            RoleBasedSuccessHandler successHandler,
            LoginFailureHandler failureHandler) throws Exception {
        http
            .authorizeHttpRequests(auth -> auth
                // Controller forward sang JSP, SiteMesh include decorator: cho phép các dispatch nội bộ
                .dispatcherTypeMatchers(DispatcherType.FORWARD, DispatcherType.INCLUDE, DispatcherType.ERROR).permitAll()
                .requestMatchers("/static/**", "/uploads/**", "/favicon.ico", "/error").permitAll()
                .requestMatchers("/", "/login", "/register").permitAll()
                .requestMatchers("/admin", "/admin/**").hasRole("ADMIN")
                .anyRequest().authenticated())
            .formLogin(form -> form
                .loginPage("/login")
                .loginProcessingUrl("/login")
                .usernameParameter("username") // nhận username hoặc email
                .passwordParameter("password")
                .successHandler(successHandler)
                .failureHandler(failureHandler)
                .permitAll())
            .logout(logout -> logout
                .logoutUrl("/logout") // POST + CSRF token
                .logoutSuccessUrl("/login?logout")
                .invalidateHttpSession(true)
                .clearAuthentication(true)
                .deleteCookies("JSESSIONID")
                .permitAll())
            .sessionManagement(session -> session
                .sessionFixation(fixation -> fixation.migrateSession()))
            .exceptionHandling(ex -> ex.accessDeniedPage("/403"));
        return http.build();
    }
}
