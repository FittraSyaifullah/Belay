import Link from "next/link";
import {
  Mountain,
  ShieldCheck,
  Compass,
  Briefcase,
  CalendarCheck,
  ArrowRight,
  BadgeCheck,
} from "lucide-react";
import { Button } from "@/components/ui/button";
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";

const modules = [
  {
    icon: ShieldCheck,
    title: "Logbook",
    description:
      "A verifiable professional record. Upload certifications, log activity hours, and export a portable portfolio that travels with you.",
  },
  {
    icon: Compass,
    title: "Route Card",
    description:
      "A clear map of your career pathway. See the certs, hours, and experience that separate you from your next qualification.",
  },
  {
    icon: Briefcase,
    title: "Base Camp",
    description:
      "A structured marketplace for talent. Providers post jobs and see only eligible facilitators; bookings need double opt-in.",
  },
  {
    icon: CalendarCheck,
    title: "Camp Operations",
    description:
      "Provider tooling for camp schedules, participant manifests, and team readiness — with authorization guardrails built in.",
  },
];

const audiences = [
  {
    label: "For Facilitators",
    headline: "One profile that proves your experience.",
    points: [
      "Verified certs and logged hours in one place",
      "Portable record — zero lock-in, export anytime",
      "Get booked on verified skill, not network speed",
    ],
  },
  {
    label: "For Providers",
    headline: "Hire qualified staff with confidence.",
    points: [
      "See only facilitators who are eligible and available",
      "Book freelance staff in under five minutes",
      "Know your team's readiness without chasing individuals",
    ],
  },
];

export default function Home() {
  return (
    <div className="flex min-h-screen flex-col">
      <header className="border-b">
        <div className="mx-auto flex h-16 w-full max-w-6xl items-center justify-between px-6">
          <div className="flex items-center gap-2 font-semibold">
            <Mountain className="h-5 w-5" />
            <span>Belay</span>
          </div>
          <nav className="flex items-center gap-2">
            <Button variant="ghost" size="sm" asChild>
              <Link href="#modules">Product</Link>
            </Button>
            <Button size="sm" asChild>
              <Link href="#get-started">Get started</Link>
            </Button>
          </nav>
        </div>
      </header>

      <main className="flex-1">
        {/* Hero */}
        <section className="mx-auto w-full max-w-6xl px-6 py-24 text-center">
          <Badge variant="secondary" className="mb-6">
            Singapore Outdoor Adventure Education
          </Badge>
          <h1 className="mx-auto max-w-3xl text-balance text-4xl font-bold tracking-tight sm:text-5xl">
            The professional backbone for outdoor adventure educators
          </h1>
          <p className="mx-auto mt-6 max-w-2xl text-balance text-lg text-muted-foreground">
            Belay is where facilitators build verifiable careers and providers
            hire with confidence — replacing WhatsApp threads and paper records
            with one portable professional standard.
          </p>
          <div className="mt-8 flex items-center justify-center gap-3">
            <Button size="lg" asChild>
              <Link href="#get-started">
                Get started
                <ArrowRight className="ml-2 h-4 w-4" />
              </Link>
            </Button>
            <Button size="lg" variant="outline" asChild>
              <Link href="#modules">Explore the product</Link>
            </Button>
          </div>
        </section>

        {/* Modules */}
        <section id="modules" className="border-t bg-muted/30">
          <div className="mx-auto w-full max-w-6xl px-6 py-20">
            <h2 className="text-center text-3xl font-bold tracking-tight">
              Four modules, one professional record
            </h2>
            <p className="mx-auto mt-3 max-w-2xl text-center text-muted-foreground">
              From your first certification to a fully staffed camp, Belay covers
              the full lifecycle.
            </p>
            <div className="mt-12 grid gap-6 sm:grid-cols-2">
              {modules.map((m) => (
                <Card key={m.title}>
                  <CardHeader>
                    <div className="mb-2 flex h-10 w-10 items-center justify-center rounded-lg bg-primary text-primary-foreground">
                      <m.icon className="h-5 w-5" />
                    </div>
                    <CardTitle>{m.title}</CardTitle>
                    <CardDescription>{m.description}</CardDescription>
                  </CardHeader>
                </Card>
              ))}
            </div>
          </div>
        </section>

        {/* Audiences */}
        <section className="mx-auto w-full max-w-6xl px-6 py-20">
          <div className="grid gap-6 md:grid-cols-2">
            {audiences.map((a) => (
              <Card key={a.label}>
                <CardHeader>
                  <Badge variant="outline" className="w-fit">
                    {a.label}
                  </Badge>
                  <CardTitle className="mt-2 text-2xl">{a.headline}</CardTitle>
                </CardHeader>
                <CardContent>
                  <ul className="space-y-3">
                    {a.points.map((p) => (
                      <li key={p} className="flex items-start gap-2 text-sm">
                        <BadgeCheck className="mt-0.5 h-4 w-4 shrink-0 text-primary" />
                        <span>{p}</span>
                      </li>
                    ))}
                  </ul>
                </CardContent>
              </Card>
            ))}
          </div>
        </section>

        {/* CTA */}
        <section id="get-started" className="border-t bg-muted/30">
          <div className="mx-auto w-full max-w-3xl px-6 py-20 text-center">
            <h2 className="text-3xl font-bold tracking-tight">
              Built for Singapore&apos;s OAE sector
            </h2>
            <p className="mt-4 text-muted-foreground">
              ~600 facilitators. ~40 providers. One shared professional standard.
              This is the project scaffold — modules ship in phases per the
              product roadmap.
            </p>
            <div className="mt-8">
              <Button size="lg" asChild>
                <Link href="https://github.com/FittraSyaifullah/belay">
                  View on GitHub
                  <ArrowRight className="ml-2 h-4 w-4" />
                </Link>
              </Button>
            </div>
          </div>
        </section>
      </main>

      <footer className="border-t">
        <div className="mx-auto flex h-16 w-full max-w-6xl items-center justify-between px-6 text-sm text-muted-foreground">
          <span>Belay</span>
          <span>MVP scaffold · {new Date().getFullYear()}</span>
        </div>
      </footer>
    </div>
  );
}
