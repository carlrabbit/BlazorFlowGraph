// Review scenario identifiers and their binding metadata. The IDs are part of the evidence contract:
// eng/screenshots.ps1 validates -Scenario against the same list before any host is started.
export const scenarioIds = [
    "minimal",
    "linear",
    "branching",
    "grouped",
    "supporting-inputs",
    "incremental",
    "semantic",
    "dense",
    "path-context",
    "diagnostics",
    "themes",
    "search-context",
    "change-states",
    "layout",
] as const;

export type ScenarioId = (typeof scenarioIds)[number];

export interface ImageRecord {
    readonly file: string;
    readonly route: string;
    readonly renderPath: "live" | "static" | "index";
    readonly state: string;
    readonly expected: string;
    readonly observed: string;
    readonly width: number;
    readonly height: number;
    readonly bytes: number;
}

export interface ScenarioRecord {
    readonly scenario: string;
    status: "complete" | "failed";
    error?: string;
    readonly images: ImageRecord[];
    readonly pageErrors: string[];
}
