Shader "Basics/BasicShader"
{
	Properties
	{
		// ShaderFriendlyName(HumanFriendlyName, Property)
		_BaseColor("Base Color", Color) = (1, 1, 1, 1)
	}

	SubShader
	{
		Tags
		{
			"RenderPipeline" = "UniversalPipeline"
			"RenderType" = "Opaque" //or "Transparent"
			"Queue" = "Geometry" //or "Transparent"
		}

		Pass 
		{
			//HLSL Code is written in this block
			HLSLPROGRAM
			#pragma vertex vert
			#pragma fragment frag

			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

			float4 _BaseColor;

			struct appData 
			{
				float4 positionOS : POSITION;	//object space
			};

			struct v2f	//vertex to fragment
			{
				float4 positionCS : SV_POSITION;	//clip space
			};

			v2f vert(appData v)
			{
				v2f output = (v2f)0;	// make sure that struct has default values
				output.positionCS = TransformObjectToHClip(v.positionOS);
				return output;
			}

			float4 frag(v2f input) : SV_TARGET
			{
				return _BaseColor;
			}

			ENDHLSL
		}
	}
}