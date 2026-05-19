from django.http import HttpResponse


def home(request):
    return HttpResponse("tasker bootstrap OK\n", content_type="text/plain")
