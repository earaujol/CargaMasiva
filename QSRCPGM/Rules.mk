# Rules.mk - QSRCPGM
# Reglas de compilación para programas SQLRPGLE y módulos
# Proyecto: Carga Masiva de Clientes

include ../common.mk

# Definiciones de objetos
MODULES = MAESTRO_CLIENTES_CRUD
PROGRAMS = LDBCARGAP

# Objetos compilados
COMPILED_MODULES = $(addprefix $(OBJDIR)/,$(MODULES))
COMPILED_PROGRAMS = $(addprefix $(OBJDIR)/,$(PROGRAMS))

# Target por defecto
all: $(COMPILED_MODULES) $(COMPILED_PROGRAMS)

# Compilación de módulos SQLRPGLE
$(OBJDIR)/%: %.SQLRPGLE
	@echo "Compilando módulo SQLRPGLE: $<"
	@-liblist -a $(LIBL) && $(SQLRPGLE) OBJ=$@ SRC=$< TGTRLS=*CURRENT

# Compilación de programas SQLRPGLE
$(OBJDIR)/%: %.SQLRPGLE
	@echo "Compilando programa SQLRPGLE: $<"
	@-liblist -a $(LIBL) && $(SQLRPGLE) OBJ=$@ SRC=$< TGTRLS=*CURRENT BNDDIR=$(BNDDIR)

# Limpieza
clean:
	@echo "Limpiando objetos compilados en $(OBJDIR)"
	@-rm -f $(COMPILED_MODULES) $(COMPILED_PROGRAMS)

.PHONY: all clean
