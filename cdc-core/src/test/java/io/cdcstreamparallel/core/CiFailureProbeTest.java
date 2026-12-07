package io.cdcstreamparallel.core;

import static org.junit.jupiter.api.Assertions.fail;

import org.junit.jupiter.api.Test;

class CiFailureProbeTest {
    @Test
    void reportsIntentionalFailureToCi() {
        fail("Intentional POC 0 CI failure propagation probe");
    }
}
