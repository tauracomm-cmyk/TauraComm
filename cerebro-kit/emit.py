#!/usr/bin/env python3
"""Registra eventos locais do painel Cérebro. Usa apenas a biblioteca padrão."""
import argparse
import datetime
import fcntl
import json
import sys
import uuid
from pathlib import Path

BASE = Path(__file__).resolve().parent
EVENTS = BASE / "data" / "eventos.jsonl"
PHASES = ("input", "processing", "output")


def load_agents():
    with open(BASE / "agentes.json", encoding="utf-8") as f:
        return json.load(f)


def record(agent, phase, summary):
    ids = [a["id"] for a in load_agents()]
    if agent not in ids:
        raise ValueError("Agente desconhecido: " + str(agent))
    if phase not in PHASES:
        raise ValueError("Fase inválida: " + str(phase))
    summary = summary.strip()
    if not summary or len(summary) > 280:
        raise ValueError("O resumo deve ter entre 1 e 280 caracteres.")
    event = {
        "id": str(uuid.uuid4()),
        "time": datetime.datetime.now(datetime.timezone.utc).isoformat(),
        "agent": agent,
        "phase": phase,
        "summary": summary,
    }
    EVENTS.parent.mkdir(parents=True, exist_ok=True)
    with open(EVENTS, "a", encoding="utf-8") as f:
        fcntl.flock(f.fileno(), fcntl.LOCK_EX)
        f.write(json.dumps(event, ensure_ascii=False) + "\n")
        f.flush()
        fcntl.flock(f.fileno(), fcntl.LOCK_UN)
    return event


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--agent", required=True, help="id do agente em agentes.json")
    p.add_argument("--phase", required=True, choices=PHASES)
    p.add_argument("--summary", required=True, help="resumo curto do evento")
    args = p.parse_args()
    try:
        event = record(args.agent, args.phase, args.summary)
    except ValueError as e:
        print(str(e), file=sys.stderr)
        return 1
    print(json.dumps(event, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
