package com.commerce.api.service;

import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.chrono.HijrahDate;
import java.time.temporal.ChronoField;
import java.util.Optional;

/** Ramadan, Eid al-Fitr and Eid al-Adha computed from the JDK's Hijri calendar (Umm al-Qura). */
public final class EvenementCalendrier {

    public static final int RAMADAN = 0, PRE_RAMADAN = 1, EID_FITR = 2, EID_ADHA = 3, WEEKEND = 4;
    public static final int NB_FLAGS = 5;

    public record Evenement(String nom, int jours) {}

    private EvenementCalendrier() {}

    private static int mois(LocalDate d) {
        return HijrahDate.from(d).get(ChronoField.MONTH_OF_YEAR);
    }

    private static int jour(LocalDate d) {
        return HijrahDate.from(d).get(ChronoField.DAY_OF_MONTH);
    }

    private static boolean debutRamadan(LocalDate d) { return mois(d) == 9 && jour(d) == 1; }
    private static boolean debutFitr(LocalDate d) { return mois(d) == 10 && jour(d) == 1; }
    private static boolean jourAdha(LocalDate d) { return mois(d) == 12 && jour(d) == 10; }

    /** 0/1 flags for one day: ramadan, pre-ramadan, eid al-fitr, eid al-adha, weekend. */
    public static int[] flags(LocalDate d) {
        int[] f = new int[NB_FLAGS];
        f[RAMADAN] = mois(d) == 9 ? 1 : 0;
        for (int k = 1; k <= 10; k++) if (debutRamadan(d.plusDays(k))) f[PRE_RAMADAN] = 1;
        for (int k = -2; k <= 5; k++) if (debutFitr(d.plusDays(k))) f[EID_FITR] = 1;
        for (int k = -2; k <= 7; k++) if (jourAdha(d.plusDays(k))) f[EID_ADHA] = 1;
        DayOfWeek w = d.getDayOfWeek();
        f[WEEKEND] = (w == DayOfWeek.SATURDAY || w == DayOfWeek.SUNDAY) ? 1 : 0;
        return f;
    }

    /** Next event within maxJours days (ramadan, eid_fitr, eid_adha), or the current Ramadan. */
    public static Optional<Evenement> prochain(LocalDate from, int maxJours) {
        if (mois(from) == 9) return Optional.of(new Evenement("ramadan", 0));
        for (int k = 0; k <= maxJours; k++) {
            LocalDate d = from.plusDays(k);
            if (debutRamadan(d)) return Optional.of(new Evenement("ramadan", k));
            if (debutFitr(d)) return Optional.of(new Evenement("eid_fitr", k));
            if (jourAdha(d)) return Optional.of(new Evenement("eid_adha", k));
        }
        return Optional.empty();
    }
}