import { Injectable, OnApplicationBootstrap, OnApplicationShutdown } from "@nestjs/common";

/**
 * Keeps the worker process running while it has no jobs.
 * TODO: remove when the job queue is added, because its connection keeps the process running.
 */
@Injectable()
export class KeepAliveService implements OnApplicationBootstrap, OnApplicationShutdown {
  private timer?: NodeJS.Timeout;

  onApplicationBootstrap(): void {
    this.timer = setInterval(() => undefined, 60_000);
  }

  onApplicationShutdown(): void {
    clearInterval(this.timer);
  }
}
