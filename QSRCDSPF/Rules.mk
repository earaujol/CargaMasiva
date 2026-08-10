# Rules.mk - QSRCDSPF
# Reglas de compilación para Display Files (DDS)
# Proyecto: Carga Masiva de Clientes

include ../common.mk

# Definiciones de objetos Display Files
DSPFILES = LDBCARGA

# Objetos compilados
COMPILED_DSPF = $(addprefix $(OBJDIR)/,$(DSPFILES))

# Target por defecto
all: $(COMPILED_DSPF)

# Compilación de Display Files (DDS)
$(OBJDIR)/%: %.DSPF
	@echo "Compilando Display File: $<"
	@-liblist -a $(LIBL) && $(CRTSRCPF) FILE=$(CURLIB)/QSRCDSPF MBR=$* SRCTYPE(DSPF)
	@-$(CRTDSPF) FILE($(CURLIB)/$*) SRCFILE($(CURLIB)/QSRCDSPF) SRCMBR($*)

# Alternativa: Usar CRTDSPF directamente (recomendado para IBM i moderno)
# $(OBJDIR)/%: %.dspf
# 	@echo "Compilando Display File: $<"
# 	@-liblist -a $(LIBL) && $(CRTDSPF) FILE($(CURLIB)/$*) SRCFILE($(CURLIB)/QSRCDSPF) SRCMBR($*)

# Limpieza
clean:
	@echo "Limpiando Display Files compilados"
	@-for dspf in $(DSPFILES); do \
		$(DLTOBJ) OBJ($(CURLIB)/$$dspf) OBJTYPE(FILE) > /dev/null 2>&1 || true; \
	done

.PHONY: all clean
