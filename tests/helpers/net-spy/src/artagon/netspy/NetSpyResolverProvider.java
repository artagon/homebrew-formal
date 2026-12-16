package artagon.netspy;

import java.io.IOException;
import java.net.InetAddress;
import java.net.UnknownHostException;
import java.net.spi.InetAddressResolver;
import java.net.spi.InetAddressResolverProvider;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardOpenOption;
import java.util.Arrays;
import java.util.stream.Stream;

/**
 * Offline JVM DNS-spy InetAddressResolverProvider (JEP 418, Java 18+).
 *
 * Logs every DNS lookup attempt to ARTAGON_NET_SPY_LOG (or system property
 * artagon.netspy.log) and rejects all lookups with UnknownHostException so zero
 * packets leave the host during telemetry verification tests.
 */
public final class NetSpyResolverProvider extends InetAddressResolverProvider {

  private static String resolveLogPath() {
    final String prop = System.getProperty("artagon.netspy.log");
    if (prop != null && !prop.isEmpty()) {
      return prop;
    }
    return System.getenv("ARTAGON_NET_SPY_LOG");
  }

  private static synchronized void record(final String entry) {
    final String logPath = resolveLogPath();
    if (logPath == null || logPath.isEmpty()) {
      return;
    }
    try {
      final Path path = Path.of(logPath);
      final Path parent = path.getParent();
      if (parent != null) {
        Files.createDirectories(parent);
      }
      Files.writeString(
          path,
          entry + "\n",
          StandardCharsets.UTF_8,
          StandardOpenOption.CREATE,
          StandardOpenOption.APPEND);
    } catch (final IOException ignored) {
      // Best-effort diagnostic logging; lookup is still rejected below.
    }
  }

  @Override
  public InetAddressResolver get(final Configuration configuration) {
    return new InetAddressResolver() {
      @Override
      public Stream<InetAddress> lookupByName(
          final String host, final LookupPolicy lookupPolicy) throws UnknownHostException {
        record("LOOKUP_NAME " + host);
        throw new UnknownHostException("Blocked by artagon net-spy: " + host);
      }

      @Override
      public String lookupByAddress(final byte[] addr) throws UnknownHostException {
        record("LOOKUP_ADDR " + Arrays.toString(addr));
        throw new UnknownHostException("Blocked by artagon net-spy reverse lookup");
      }
    };
  }

  @Override
  public String name() {
    return "Artagon NetSpy InetAddressResolverProvider";
  }
}
