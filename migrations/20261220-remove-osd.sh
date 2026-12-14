# The OSD is gone (wasdjy-bar shows volume and brightness): copying the files doesn't remove
# it from an existing install.
rm -f "$HOME/.config/quickshell"/{modules/Osd.qml,services/SinkAudio.qml,components/Slider.qml}
