from rest_framework import serializers
from .models import OfertaModel
from comerciante.models import ComercianteModel



################################################
##  OfertaSerializer
##Un serializer que se genera automáticamente a partir del modelo
################################################

class OfertaSerializer(serializers.ModelSerializer):
    class Meta:
        model = OfertaModel
        fields = '__all__'
    def create(self, validated_data):
        # Como ejemplo para primera iteracion se tomará
        # un comerciante que ya existe en la BD
        #Ya que ahorita no se estan tomando datos personales
        comerciante_default = ComercianteModel.objects.first()
        if not comerciante_default:
            raise serializers.ValidationError("No existe ningún comerciante en la base de datos.")
        validated_data['id_comerciante'] = comerciante_default
        return super().create(validated_data)
