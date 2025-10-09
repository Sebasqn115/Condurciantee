from django.shortcuts import render
from rest_framework import viewsets

from .models import OfertaModel
from .serializers import OfertaSerializer


################################################
##  OfertaViewSet
##Se creo la OfertaViewSet (get,post,put,delete
## de las ofertas)
##Se están manejando todas las operaciones CRUD.
################################################

class OfertaViewSet(viewsets.ModelViewSet):

    #Todos los registros de la tabla
    queryset = OfertaModel.objects.all()

    #El Serializer se usará para convertir los
    #objetos de la BD a JSON y al contrario.
    serializer_class = OfertaSerializer
