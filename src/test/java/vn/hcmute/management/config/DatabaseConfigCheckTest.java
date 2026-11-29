package vn.hcmute.management.config;

import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import org.junit.jupiter.api.Test;
import org.springframework.boot.bootstrap.DefaultBootstrapContext;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.context.event.ApplicationEnvironmentPreparedEvent;
import org.springframework.mock.env.MockEnvironment;

class DatabaseConfigCheckTest {

    private static ApplicationEnvironmentPreparedEvent event(MockEnvironment env) {
        return new ApplicationEnvironmentPreparedEvent(new DefaultBootstrapContext(), new SpringApplication(),
                new String[0], env);
    }

    @Test
    void missingCredentialsStopWithClearMessage() {
        MockEnvironment env = new MockEnvironment().withProperty("spring.datasource.username", "")
                .withProperty("spring.datasource.password", "");
        assertThatThrownBy(() -> new DatabaseConfigCheck().onApplicationEvent(event(env)))
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining("application-local.properties");
    }

    @Test
    void presentCredentialsPass() {
        MockEnvironment env = new MockEnvironment().withProperty("spring.datasource.username", "someone")
                .withProperty("spring.datasource.password", "secret");
        assertThatCode(() -> new DatabaseConfigCheck().onApplicationEvent(event(env))).doesNotThrowAnyException();
    }
}
