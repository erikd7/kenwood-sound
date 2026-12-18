ETC_DIR=/etc/kenwood-sound
BIN_DIR=/usr/local/bin
SYSTEMD_DIR=/etc/systemd/system

PROJECT_NAME=kenwood-sound

.PHONY: install uninstall reinstall enable disable status

install:
	@echo "Installing $(PROJECT_NAME)..."

	sudo apt update

	# Config dir
	sudo mkdir -p $(ETC_DIR)

	# Copy config first so install scripts can check device.json
	sudo cp config/device.json $(ETC_DIR)/device.json
	sudo cp config/default.device.json $(ETC_DIR)/default.device.json

	# Overlay
	sudo cp -r overlay/etc/* /etc/ || true

	# Setup scripts
	sudo cp services/setup/setup.sh $(BIN_DIR)/$(PROJECT_NAME)-setup
	sudo cp services/snapserver/setup.sh $(BIN_DIR)/$(PROJECT_NAME)-snapserver-setup
	sudo cp services/snapweb/setup.sh $(BIN_DIR)/$(PROJECT_NAME)-snapweb-setup
	sudo cp services/kenwood_sound_ui/setup.sh $(BIN_DIR)/$(PROJECT_NAME)-kenwood-sound-ui-setup
	sudo cp services/librespot/setup.sh $(BIN_DIR)/$(PROJECT_NAME)-librespot-setup
	sudo cp services/shairport-sync/setup.sh $(BIN_DIR)/$(PROJECT_NAME)-shairport-setup
	sudo cp services/plexamp/setup.sh $(BIN_DIR)/$(PROJECT_NAME)-plexamp-setup
	sudo cp services/caldera/setup.sh $(BIN_DIR)/$(PROJECT_NAME)-caldera-setup
	sudo cp services/start-services.sh $(BIN_DIR)/$(PROJECT_NAME)-start
	sudo chmod +x $(BIN_DIR)/$(PROJECT_NAME)-*

	# Shutdown listener script and unit
	sudo cp services/graceful-shutdown/shutdown-listener.sh $(BIN_DIR)/shutdown-listener.sh
	sudo chmod +x $(BIN_DIR)/shutdown-listener.sh

	# Systemd service files
	sudo cp services/setup/setup.service $(SYSTEMD_DIR)/
	sudo cp services/librespot/librespot.service $(SYSTEMD_DIR)/
	sudo cp services/plexamp/plexamp.service $(SYSTEMD_DIR)/
	sudo cp services/caldera/caldera.service $(SYSTEMD_DIR)/
	sudo cp services/snapserver/snapserver.service $(SYSTEMD_DIR)/
	sudo cp services/snapclient/snapclient.service $(SYSTEMD_DIR)/
	sudo cp services/ui.service $(SYSTEMD_DIR)/
	sudo cp services/kenwood-sound.service $(SYSTEMD_DIR)/
	sudo cp services/shairport-sync/shairport-sync.service $(SYSTEMD_DIR)/
	sudo cp services/graceful-shutdown/shutdown-listener.service $(SYSTEMD_DIR)/

	# Install deps (install scripts check device.json and exit early if not needed)
	sudo bash services/install.sh

	sudo systemctl daemon-reload
	@echo "Install complete."

	sudo systemctl restart setup.service
	@echo "Config applied."

enable:
	sudo systemctl enable setup.service
	sudo systemctl enable plexamp.service
	@if sudo bash -c '. /etc/kenwood-sound/kenwood-sound.env && [ "$$USE_CALDERA" = "true" ] && { [ "$$ROLE" = "server" ] || [ "$$ROLE" = "both" ]; }'; then sudo systemctl enable caldera.service; fi
	sudo systemctl enable librespot.service
	sudo systemctl enable snapserver.service
	sudo systemctl enable snapclient.service
	sudo systemctl enable ui.service
	sudo systemctl enable shairport-sync.service
	sudo systemctl enable kenwood-sound.service
	sudo systemctl enable shutdown-listener.service

disable:
	sudo systemctl disable setup.service || true
	sudo systemctl disable plexamp.service || true
	sudo systemctl disable caldera.service || true
	sudo systemctl disable librespot.service || true
	sudo systemctl disable snapserver.service || true
	sudo systemctl disable snapclient.service || true
	sudo systemctl disable ui.service || true
	sudo systemctl disable shairport-sync.service || true
	sudo systemctl disable kenwood-sound.service || true
	sudo systemctl disable shutdown-listener.service || true

uninstall:
	@echo "Uninstalling..."
	sudo systemctl stop kenwood-sound.service || true
	sudo systemctl stop setup.service || true
	sudo systemctl stop plexamp.service || true
	sudo systemctl stop caldera.service || true
	sudo systemctl stop librespot.service || true
	sudo systemctl stop shairport-sync.service || true
	sudo systemctl stop snapserver.service || true
	sudo systemctl stop snapclient.service || true
	sudo systemctl stop ui.service || true
	sudo systemctl stop shutdown-listener.service || true

	sudo systemctl disable setup.service || true
	sudo systemctl disable plexamp.service || true
	sudo systemctl disable caldera.service || true
	sudo systemctl disable librespot.service || true
	sudo systemctl disable snapserver.service || true
	sudo systemctl disable snapclient.service || true
	sudo systemctl disable shairport-sync.service || true
	sudo systemctl disable ui.service || true
	sudo systemctl disable shutdown-listener.service || true

	sudo rm -f $(SYSTEMD_DIR)/setup.service
	sudo rm -f $(SYSTEMD_DIR)/plexamp.service
	sudo rm -f $(SYSTEMD_DIR)/caldera.service
	sudo rm -f $(SYSTEMD_DIR)/librespot.service
	sudo rm -f $(SYSTEMD_DIR)/snapserver.service
	sudo rm -f $(SYSTEMD_DIR)/snapclient.service
	sudo rm -f $(SYSTEMD_DIR)/ui.service
	sudo rm -f $(SYSTEMD_DIR)/shairport-sync.service
	sudo rm -f $(SYSTEMD_DIR)/kenwood-sound.service
	sudo rm -f $(SYSTEMD_DIR)/shutdown-listener.service

	sudo rm -f $(BIN_DIR)/$(PROJECT_NAME)-setup
	sudo rm -f $(BIN_DIR)/$(PROJECT_NAME)-snapserver-setup
	sudo rm -f $(BIN_DIR)/$(PROJECT_NAME)-snapweb-setup
	sudo rm -f $(BIN_DIR)/$(PROJECT_NAME)-kenwood-sound-ui-setup
	sudo rm -f $(BIN_DIR)/$(PROJECT_NAME)-librespot-setup
	sudo rm -f $(BIN_DIR)/$(PROJECT_NAME)-shairport-setup
	sudo rm -f $(BIN_DIR)/$(PROJECT_NAME)-plexamp-setup
	sudo rm -f $(BIN_DIR)/$(PROJECT_NAME)-caldera-setup
	sudo rm -f $(BIN_DIR)/$(PROJECT_NAME)-start
	sudo rm -f $(BIN_DIR)/shutdown-listener.sh

	sudo systemctl daemon-reload
	@echo "Uninstall complete."

reinstall: uninstall install enable start

start:
	sudo systemctl start kenwood-sound.service

status:
	systemctl status setup || true
	systemctl status snapserver || true
	systemctl status snapclient || true
	systemctl status ui || true
	systemctl status plexamp || true
	systemctl status caldera || true
	systemctl status librespot || true
	systemctl status shairport-sync || true
	systemctl status kenwood-sound || true
	systemctl status shutdown-listener || true
