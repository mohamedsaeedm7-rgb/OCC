import { Injectable, CanActivate, ExecutionContext } from '@nestjs/common';
import { Observable } from 'rxjs';

/**
 * JWT Authentication Guard (Stub)
 * TODO: Implement actual JWT verification
 */
@Injectable()
export class JwtAuthGuard implements CanActivate {
  canActivate(
    context: ExecutionContext,
  ): boolean | Promise<boolean> | Observable<boolean> {
    // STUB: Always allow for now
    // TODO: Implement JWT token validation
    return true;
  }
}
