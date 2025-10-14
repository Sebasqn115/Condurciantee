from rest_framework import serializers
from .models import ConductorM


################################################
##  ConductorSerializers
## Todos los campos del  modelo
## Un serializer que se genera automáticamente a partir del modelo
################################################

class ConductorSerializer(serializers.ModelSerializer):
    class Meta:
        model = ConductorM
        fields = '__all__'