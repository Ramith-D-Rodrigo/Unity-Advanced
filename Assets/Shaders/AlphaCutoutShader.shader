Shader "Basics/AlphaCutoutShader"
{
	Properties
	{
		// ShaderFriendlyName(HumanFriendlyName, Property)
		_BaseColor("Base Color", Color) = (1, 1, 1, 1)
		_BaseTexture("Base Texture", 2D) = "white" {}
		_AlphaThreshold("Alpha Threshold", Range(0.0,1.0)) = 0.5
	}

	SubShader
	{
		Tags
		{
			"RenderPipeline" = "UniversalPipeline"
			"RenderType" = "Opaque" //or "Transparent"
			"Queue" = "AlphaTest"
		}

		Pass 
		{
			//HLSL Code is written in this block
			HLSLPROGRAM
			#pragma vertex vert
			#pragma fragment frag

			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

			CBUFFER_START(UnityPerMaterial)
				float4 _BaseColor;
				float4 _BaseTexture_ST; // Scaling and Translation
				float _AlphaThreshold;
			CBUFFER_END

			TEXTURE2D(_BaseTexture);
			SAMPLER(sampler_BaseTexture);

			struct appData 
			{
				float4 positionOS : POSITION;	//object space
				float2 textureUV: TEXCOORD0;
			};

			struct v2f	//vertex to fragment
			{
				float4 positionCS : SV_POSITION;	//clip space
				float2 textureUV : TEXCOORD0;
			};

			v2f vert(appData v)
			{
				v2f output = (v2f)0;	// make sure that struct has default values
				output.positionCS = TransformObjectToHClip(v.positionOS);
				output.textureUV = TRANSFORM_TEX(v.textureUV, _BaseTexture);	//to consider the scaling and translation
				return output;
			}

			float4 frag(v2f input) : SV_TARGET
			{
				float4 textureColor = SAMPLE_TEXTURE2D(_BaseTexture, sampler_BaseTexture, input.textureUV) * _BaseColor;

				//if(textureColor.a < _AlphaThreshold) 
				//{
				//	discard;
				//}

				clip(textureColor.a - _AlphaThreshold); // Alpha Cutout
				return textureColor;
			}

			ENDHLSL
		}
	}
}