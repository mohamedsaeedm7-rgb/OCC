import { Injectable, Logger } from '@nestjs/common';
import { PrismaService } from '../../common/prisma/prisma.service';

/**
 * Legality Rule Engine
 * Validates crew pairings against FAR/EASA regulations
 */
@Injectable()
export class LegalityService {
  private readonly logger = new Logger(LegalityService.name);

  constructor(private prisma: PrismaService) {}

  /**
   * Check pairing legality against all applicable rules
   */
  async checkPairingLegality(pairingId: string) {
    const pairing = await this.prisma.pairings.findUnique({
      where: { id: pairingId },
      include: {
        base_airport: true,
      },
    });

    if (!pairing) {
      throw new Error('Pairing not found');
    }

    // Get applicable rules
    const rules = await this.getApplicableRules(pairing);

    const violations = [];
    let isLegal = true;

    // Check FDP (Flight Duty Period)
    const fdpCheck = this.checkFDP(pairing, rules);
    if (!fdpCheck.legal) {
      violations.push(fdpCheck);
      isLegal = false;
    }

    // Check Flight Time
    const flightTimeCheck = this.checkFlightTime(pairing, rules);
    if (!flightTimeCheck.legal) {
      violations.push(flightTimeCheck);
      isLegal = false;
    }

    // Check Duty Time
    const dutyTimeCheck = this.checkDutyTime(pairing, rules);
    if (!dutyTimeCheck.legal) {
      violations.push(dutyTimeCheck);
      isLegal = false;
    }

    // Check Rest Requirements
    const restCheck = await this.checkRest(pairing, rules);
    if (!restCheck.legal) {
      violations.push(restCheck);
      isLegal = false;
    }

    // Update pairing legality status
    await this.prisma.pairings.update({
      where: { id: pairingId },
      data: {
        legality_status: isLegal ? 'LEGAL' : 'ILLEGAL',
        violations: violations.length > 0 ? violations : null,
      },
    });

    return {
      pairing_id: pairingId,
      legal: isLegal,
      violations,
      checked_at: new Date(),
    };
  }

  /**
   * Get applicable legal rules for pairing
   */
  private async getApplicableRules(pairing: any) {
    const rules = await this.prisma.legal_rules.findMany({
      where: {
        is_active: true,
        OR: [
          { applicable_ranks: { has: pairing.rank } },
          { applicable_ranks: null },
        ],
      },
    });

    return rules;
  }

  /**
   * Check Flight Duty Period compliance
   */
  private checkFDP(pairing: any, rules: any[]) {
    const fdpRule = rules.find((r) => r.rule_code === 'FDP_MAX_DOMESTIC');

    if (!fdpRule) {
      return { legal: true, rule: 'FDP', message: 'No FDP rule configured' };
    }

    const maxFDP = fdpRule.parameters.max_fdp_hours;
    const actualFDP = pairing.fdp_hours || 0;

    if (actualFDP > maxFDP) {
      return {
        legal: false,
        rule: 'FDP',
        rule_code: fdpRule.rule_code,
        message: `FDP exceeds maximum: ${actualFDP}h > ${maxFDP}h`,
        actual: actualFDP,
        limit: maxFDP,
      };
    }

    return { legal: true, rule: 'FDP' };
  }

  /**
   * Check Flight Time compliance
   */
  private checkFlightTime(pairing: any, rules: any[]) {
    const flightTimeRule = rules.find(
      (r) => r.rule_code === 'FLIGHT_TIME_DAILY',
    );

    if (!flightTimeRule) {
      return {
        legal: true,
        rule: 'FLIGHT_TIME',
        message: 'No flight time rule configured',
      };
    }

    const maxFlightTime = flightTimeRule.parameters.max_flight_hours;
    const actualFlightTime = pairing.flight_hours || 0;

    if (actualFlightTime > maxFlightTime) {
      return {
        legal: false,
        rule: 'FLIGHT_TIME',
        rule_code: flightTimeRule.rule_code,
        message: `Flight time exceeds maximum: ${actualFlightTime}h > ${maxFlightTime}h`,
        actual: actualFlightTime,
        limit: maxFlightTime,
      };
    }

    return { legal: true, rule: 'FLIGHT_TIME' };
  }

  /**
   * Check Duty Time compliance
   */
  private checkDutyTime(pairing: any, rules: any[]) {
    const dutyTimeRule = rules.find((r) => r.rule_code === 'DUTY_TIME_7DAY');

    if (!dutyTimeRule) {
      return {
        legal: true,
        rule: 'DUTY_TIME',
        message: 'No duty time rule configured',
      };
    }

    const maxDutyTime = dutyTimeRule.parameters.max_duty_hours;
    const actualDutyTime = pairing.duty_hours || 0;

    if (actualDutyTime > maxDutyTime) {
      return {
        legal: false,
        rule: 'DUTY_TIME',
        rule_code: dutyTimeRule.rule_code,
        message: `Duty time exceeds maximum: ${actualDutyTime}h > ${maxDutyTime}h`,
        actual: actualDutyTime,
        limit: maxDutyTime,
      };
    }

    return { legal: true, rule: 'DUTY_TIME' };
  }

  /**
   * Check Rest Requirements
   */
  private async checkRest(pairing: any, rules: any[]) {
    const restRule = rules.find((r) => r.rule_code === 'REST_MIN_BEFORE_FDP');

    if (!restRule) {
      return {
        legal: true,
        rule: 'REST',
        message: 'No rest rule configured',
      };
    }

    const minRest = restRule.parameters.min_rest_hours;
    const actualRest = pairing.rest_hours || 0;

    if (actualRest < minRest) {
      return {
        legal: false,
        rule: 'REST',
        rule_code: restRule.rule_code,
        message: `Insufficient rest: ${actualRest}h < ${minRest}h minimum`,
        actual: actualRest,
        limit: minRest,
      };
    }

    return { legal: true, rule: 'REST' };
  }

  /**
   * Validate crew swap legality
   */
  async checkSwapLegality(fromCrewId: string, toCrewId: string, pairingId: string) {
    const [fromCrew, toCrew, pairing] = await Promise.all([
      this.prisma.crews.findUnique({ where: { id: fromCrewId } }),
      this.prisma.crews.findUnique({ where: { id: toCrewId } }),
      this.prisma.pairings.findUnique({ where: { id: pairingId } }),
    ]);

    const violations = [];

    // Check rank compatibility
    if (toCrew.rank !== pairing.rank) {
      violations.push({
        rule: 'RANK_MISMATCH',
        message: `Crew rank ${toCrew.rank} does not match pairing requirement ${pairing.rank}`,
      });
    }

    // Check qualifications
    // (Simplified - in production would check aircraft type, airports, etc.)
    const requiredQuals = pairing.legs?.aircraft_types || [];
    const crewQuals = toCrew.qualifications?.aircraft || [];

    const missingQuals = requiredQuals.filter((q) => !crewQuals.includes(q));
    if (missingQuals.length > 0) {
      violations.push({
        rule: 'QUALIFICATION_MISSING',
        message: `Crew missing qualifications: ${missingQuals.join(', ')}`,
      });
    }

    return {
      legal: violations.length === 0,
      violations,
    };
  }
}
