from rest_framework import serializers
from .models import Conductor


################################################
##  ConductorSerializers
## Todos los campos del  modelo
## Un serializer que se genera automáticamente a partir del modelo
################################################

class ConductorSerializer(serializers.ModelSerializer):
    class Meta:
        model = Conductor
        fields = '__all__'