SWIPL ?= swipl

.PHONY: run test bench bench-complet bench-resultats

run:
	$(SWIPL) main.pl

test:
	$(SWIPL) tests/run_tests.pl

# Démo : quelques mesures et duels en direct (environ une minute)
bench:
	$(SWIPL) bench/bench.pl demo

# Toutes les mesures, enregistrées dans bench/resultats/*.csv (long)
bench-complet:
	$(SWIPL) bench/bench.pl complet

# Affiche les derniers résultats enregistrés, sans rien recalculer
bench-resultats:
	@for f in bench/resultats/*.csv; do echo "== $$f"; column -s, -t $$f; echo; done
