from . import base

for _name in dir(base):
    if _name.isupper() and not _name.startswith("_"):
        globals()[_name] = getattr(base, _name)

del _name

DEBUG = True
ALLOWED_HOSTS = ["*"]

STORAGES = {
    **base.STORAGES,
    "staticfiles": {"BACKEND": "django.contrib.staticfiles.storage.StaticFilesStorage"},
}
